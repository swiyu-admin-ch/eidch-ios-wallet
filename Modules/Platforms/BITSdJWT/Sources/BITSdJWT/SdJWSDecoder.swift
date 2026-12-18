import BITClaimsPathPointer
import BITCore
import BITJWT
import FactoryKit
import Foundation
import RegexBuilder

// MARK: - SdJWSDecoderError

enum SdJWSDecoderError: AppError {
  case unsupportedDigestAlgorithm
  case invalidRawSdJwt
  case invalidJWTPayload
  case invalidDigests
  case digestNotFound
  case invalidDisclosure
  case claimAlreadyExists
  case invalidSdClaim(String)
  case reservedKeyUsage
  case duplicatedDigest
  case maximumNestingDepthExceeded
  case tooManyDisclosures

  // MARK: Internal

  var code: String {
    switch self {
    case .unsupportedDigestAlgorithm: "SJ000"
    case .invalidRawSdJwt: "SJ400"
    case .invalidJWTPayload: "SJ401"
    case .invalidDigests: "SJ402"
    case .digestNotFound: "SJ403"
    case .invalidDisclosure: "SJ404"
    case .claimAlreadyExists: "SJ405"
    case .invalidSdClaim: "SJ406"
    case .reservedKeyUsage: "SJ407"
    case .duplicatedDigest: "SJ408"
    case .maximumNestingDepthExceeded: "SJ409"
    case .tooManyDisclosures: "SJ410"
    }
  }

  var failureReason: String? {
    switch self {
    case .unsupportedDigestAlgorithm: "SD-JWT has an unsupported digest algorithm"
    case .invalidRawSdJwt: "SD-JWT has invalid format"
    case .invalidJWTPayload: "SD-JWT has not valid JSON as JWT payload"
    case .invalidDigests: "SD-JWT has invalid digests"
    case .digestNotFound: "SD-JWT has a disclosure without a referenced digest"
    case .invalidDisclosure: "SD-JWT has a disclosure with invalid format"
    case .claimAlreadyExists: "SD-JWT has a duplicate claim in different disclosures"
    case .invalidSdClaim(let claim): "SD-JWT has a forbidden claim in disclosures: \(claim)"
    case .reservedKeyUsage: "SD-JWT claim uses a reserved claim name ('...' or '_sd_alg')"
    case .duplicatedDigest: "SD-JWT has a duplicated digest"
    case .maximumNestingDepthExceeded: "SD-JWT resolved claims exceed the maximum nesting depth"
    case .tooManyDisclosures: "SD-JWT has too many disclosures"
    }
  }

  static func == (lhs: SdJWSDecoderError, rhs: SdJWSDecoderError) -> Bool {
    switch (lhs, rhs) {
    case (.unsupportedDigestAlgorithm, .unsupportedDigestAlgorithm): true
    case (.invalidRawSdJwt, .invalidRawSdJwt): true
    case (.invalidJWTPayload, .invalidJWTPayload): true
    case (.invalidDigests, .invalidDigests): true
    case (.digestNotFound, .digestNotFound): true
    case (.invalidDisclosure, .invalidDisclosure): true
    case (.claimAlreadyExists, .claimAlreadyExists): true
    case (.invalidSdClaim(_), .invalidSdClaim(_)): true
    case (.reservedKeyUsage, .reservedKeyUsage): true
    case (.duplicatedDigest, .duplicatedDigest): true
    case (.maximumNestingDepthExceeded, .maximumNestingDepthExceeded): true
    case (.tooManyDisclosures, .tooManyDisclosures): true
    default: false
    }
  }
}

// MARK: - SdJWSDecoderProtocol

public protocol SdJWSDecoderProtocol: Sendable {
  func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> SdJWS<T>
  func decodeVerified<T: JWT>(_ type: T.Type, from data: Data) async throws -> SdJWS<T>
}

// MARK: - SdJWSDecoder

public struct SdJWSDecoder: SdJWSDecoderProtocol {

  // MARK: Lifecycle

  public init(dateDecodingStrategy: JSONDecoder.DateDecodingStrategy = .secondsSince1970, nonSelectivelyDisclosableClaims: [String] = []) {
    self.dateDecodingStrategy = dateDecodingStrategy
    self.nonSelectivelyDisclosableClaims = nonSelectivelyDisclosableClaims
  }

  // MARK: Public

  public var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy
  public var nonSelectivelyDisclosableClaims: [String]

  public func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> SdJWS<T> {
    let parsed = try parse(from: data)
    let jws = try jwsDecoder.decode(type, from: parsed.jwt)
    return try decodeSdJwt(jws: jws, parsed: parsed)
  }

  public func decodeVerified<T: JWT>(_ type: T.Type, from data: Data) async throws -> SdJWS<T> {
    let parsed = try parse(from: data)
    let jws = try await jwsDecoder.decodeVerified(type, from: parsed.jwt)
    return try decodeSdJwt(jws: jws, parsed: parsed)
  }

  // MARK: Internal

  static let sdJWTSeparator = "~"
  static let maximumResolvedDepth = 32
  static let maximumDisclosureCount = 1_000

  // MARK: Private

  private struct ParsedSdJWT {
    let rawSdJWT: String
    let jwt: Data
    let disclosures: String?
    let keyBinding: String?
  }

  private enum JsonKey: String, CaseIterable {
    case sd = "_sd"
    case sdAlgorithm = "_sd_alg"
    case arrayDigest = "..."
  }

  private nonisolated(unsafe) static let jwtCharacters = OneOrMore {
    ChoiceOf {
      .word
      "-"
    }
  }

  private nonisolated(unsafe) static let jwtCapture = Capture {
    jwtCharacters
    "."
    jwtCharacters
    "."
    jwtCharacters
  }

  private nonisolated(unsafe) static let disclosuresCapture = Capture {
    OneOrMore {
      jwtCharacters
      sdJWTSeparator
    }
  }

  private nonisolated(unsafe) static let sdJWTPattern = Regex {
    jwtCapture
    sdJWTSeparator
    Optionally {
      disclosuresCapture
    }
    Optionally {
      jwtCapture
    }
  }

  @Injected(\.jwsDecoder) private var jwsDecoder: JWSDecoderProtocol
  @Injected(\.didResolverHelper) private var didResolverHelper: DidResolverHelperProtocol

  private func parse(from data: Data) throws -> ParsedSdJWT {
    let rawSdJWT = String(decoding: data, as: UTF8.self)
    guard
      let match = try Self.sdJWTPattern.wholeMatch(in: rawSdJWT)
    else { throw SdJWSDecoderError.invalidRawSdJwt }
    let (_, jwt, rawDisclosures, keyBinding) = match.output
    return ParsedSdJWT(
      rawSdJWT: rawSdJWT,
      jwt: Data(jwt.utf8),
      disclosures: rawDisclosures.flatMap(String.init),
      keyBinding: keyBinding.flatMap(String.init))
  }

  private func getKeyIdentifierDid(from jws: JWS<some JWT>) throws -> String {
    try didResolverHelper.getDid(from: jws.header.keyIdentifier)
  }

  private func decodeSdJwt<T: JWT>(jws: JWS<T>, parsed: ParsedSdJWT) throws -> SdJWS<T> {
    var payloadJSON = try decodePayloadJSON(from: Data(jws.rawPayload.utf8))
    let algorithm = try getDigestAlgorithm(from: payloadJSON)
    payloadJSON.removeValue(forKey: JsonKey.sdAlgorithm.rawValue)
    let disclosureMap = try decodeDisclosures(rawDisclosures: parsed.disclosures, algorithm: algorithm)
    var unresolvedDisclosureMap = disclosureMap
    var seenDigests = Set<SdJwtDigest>()
    var disclosures = [SdJWTDisclosure]()

    let resolvedJSON = try resolveDigestsWithDisclosures(
      json: payloadJSON,
      unresolvedDisclosureMap: &unresolvedDisclosureMap,
      seenDigests: &seenDigests,
      path: [],
      disclosures: &disclosures,
      depth: 0)
    guard unresolvedDisclosureMap.isEmpty else { throw SdJWSDecoderError.digestNotFound }

    return try SdJWS(
      jws: jws,
      payload: decodePayload(T.self, from: resolvedJSON),
      resolvedJSON: resolvedJSON,
      rawSdJWS: parsed.rawSdJWT,
      digestAlgorithm: algorithm,
      disclosures: disclosures,
      rawKeyBinding: parsed.keyBinding,
      keyIdentifierDid: getKeyIdentifierDid(from: jws))
  }

  private func decodePayloadJSON(from data: Data) throws -> JSON {
    guard
      let payload = try JSONSerialization.jsonObject(with: data) as? JSON
    else { throw SdJWSDecoderError.invalidJWTPayload }
    return payload
  }

  private func getDigestAlgorithm(from payload: JSON) throws -> SdJwtDigestAlgorithm {
    guard let rawAlgorithm = payload[JsonKey.sdAlgorithm.rawValue] else {
      return .sha256
    }
    guard
      let stringAlgorithm = rawAlgorithm as? String,
      let algorithm = SdJwtDigestAlgorithm(rawValue: stringAlgorithm) else
    {
      throw SdJWSDecoderError.unsupportedDigestAlgorithm
    }
    return algorithm
  }

  private func decodeDisclosures(rawDisclosures: String?, algorithm: SdJwtDigestAlgorithm) throws -> [SdJwtDigest: Disclosure] {
    guard let rawDisclosures else { return [:] }
    let disclosures = rawDisclosures.split(separator: Self.sdJWTSeparator)
      .map(String.init)
    guard disclosures.count <= Self.maximumDisclosureCount else {
      throw SdJWSDecoderError.tooManyDisclosures
    }
    return try disclosures
      .compactGroup(keySelector: { disclosure in
        try disclosure.digest(algorithm: algorithm)
      }, valueTransform: { disclosure in
        try decodeDisclosure(from: disclosure)
      }) { _, _ in
        throw SdJWSDecoderError.invalidDisclosure
      }
  }

  private func decodeDisclosure(from disclosure: String) throws -> Disclosure {
    guard
      let decodedDisclosure = disclosure.base64EncodedURLSafe.base64Decoded,
      let array = try decodedDisclosure.toJsonObject() as? [Any]
    else { throw SdJWSDecoderError.invalidDisclosure }
    switch array.count {
    case 3: return try decodeDisclosureWithKey(array, disclosure)
    case 2: return .array(value: array[1], disclosure: disclosure)
    default: throw SdJWSDecoderError.invalidDisclosure
    }
  }

  private func decodeDisclosureWithKey(_ array: [Any], _ disclosure: String) throws -> Disclosure {
    guard
      let key = array[1] as? String,
      !JsonKey.allCases.map(\.rawValue).contains(key),
      !nonSelectivelyDisclosableClaims.contains(key)
    else {
      throw SdJWSDecoderError.invalidSdClaim(disclosure)
    }
    return try .keyed(key: key, value: array[2], disclosure: disclosure)
  }

  private func resolveDigestsWithDisclosures(
    from payload: Any,
    unresolvedDisclosureMap: inout [SdJwtDigest: Disclosure],
    seenDigests: inout Set<SdJwtDigest>,
    path: ClaimsPathPointer,
    disclosures: inout [SdJWTDisclosure],
    recordClaim: ((ClaimsPathPointer) -> Void)?,
    depth: Int) throws
    -> Any
  {
    switch payload {
    case let json as JSON:
      let resolved = try resolveDigestsWithDisclosures(
        json: json,
        unresolvedDisclosureMap: &unresolvedDisclosureMap,
        seenDigests: &seenDigests,
        path: path,
        disclosures: &disclosures,
        recordClaim: recordClaim,
        depth: depth)
      if resolved.isEmpty { recordClaim?(path) }
      return resolved
    case let array as [Any]:
      let resolved = try resolveDigestsWithDisclosures(
        array: array,
        unresolvedDisclosureMap: &unresolvedDisclosureMap,
        seenDigests: &seenDigests,
        path: path,
        disclosures: &disclosures,
        recordClaim: recordClaim,
        depth: depth)
      if resolved.isEmpty { recordClaim?(path) }
      return resolved
    default:
      recordClaim?(path)
      return payload
    }
  }

  private func resolveDigestsWithDisclosures(
    json: JSON,
    unresolvedDisclosureMap: inout [SdJwtDigest: Disclosure],
    seenDigests: inout Set<SdJwtDigest>,
    path: ClaimsPathPointer,
    disclosures: inout [SdJWTDisclosure],
    recordClaim: ((ClaimsPathPointer) -> Void)? = nil,
    depth: Int) throws
    -> JSON
  {
    guard depth <= Self.maximumResolvedDepth else { throw SdJWSDecoderError.maximumNestingDepthExceeded }
    guard
      !json.keys.contains(JsonKey.sdAlgorithm.rawValue),
      !json.keys.contains(JsonKey.arrayDigest.rawValue)
    else { throw SdJWSDecoderError.reservedKeyUsage }
    let resolvedDigests = try json[JsonKey.sd.rawValue].flatMap {
      try resolveDigestArrayWithDisclosures($0, unresolvedDisclosureMap: &unresolvedDisclosureMap, seenDigests: &seenDigests, path: path, disclosures: &disclosures, depth: depth + 1)
    } ?? [:]
    let otherElements = json.filter { $0.key != JsonKey.sd.rawValue }
    let resolvedOtherElements: [String: Any] = try otherElements.reduce(into: [:], { dict, element in
      let elementPath = path + [.string(element.key)]
      let resolvedDigest = try resolveDigestsWithDisclosures(
        from: element.value,
        unresolvedDisclosureMap: &unresolvedDisclosureMap,
        seenDigests: &seenDigests,
        path: elementPath,
        disclosures: &disclosures,
        recordClaim: recordClaim,
        depth: depth + 1)
      dict[element.key] = resolvedDigest
    })
    return try resolvedDigests.merging(resolvedOtherElements, uniquingKeysWith: { _, _ in
      throw SdJWSDecoderError.claimAlreadyExists
    })
  }

  private func resolveDigestArrayWithDisclosures(
    _ digests: Any,
    unresolvedDisclosureMap: inout [SdJwtDigest: Disclosure],
    seenDigests: inout Set<SdJwtDigest>,
    path: ClaimsPathPointer,
    disclosures: inout [SdJWTDisclosure],
    depth: Int) throws
    -> JSON
  {
    let digests = try decodeDigestArray(digests, seenDigests: &seenDigests)
    let unresolvedDisclosures = digests.compactMap { unresolvedDisclosureMap[$0] } // ignore decoys
    for digest in digests {
      unresolvedDisclosureMap.removeValue(forKey: digest)
    }
    return try unresolvedDisclosures.compactGroup(
      keySelector: { disclosureElement in
        guard case .keyed(let key, _, _) = disclosureElement else { throw SdJWSDecoderError.invalidDisclosure }
        return key
      }, valueTransform: { disclosure in
        guard case .keyed(let key, let value, let disclosure) = disclosure else { throw SdJWSDecoderError.invalidDisclosure }
        return try resolveDisclosure(
          disclosure,
          value: value,
          unresolvedDisclosureMap: &unresolvedDisclosureMap,
          seenDigests: &seenDigests,
          path: path + [.string(key)],
          disclosures: &disclosures,
          depth: depth)
      }, uniquingKeysWith: { _, _ -> Any in
        throw SdJWSDecoderError.claimAlreadyExists
      })
  }

  private func decodeDigestArray(_ digests: Any, seenDigests: inout Set<SdJwtDigest>) throws -> [SdJwtDigest] {
    guard let digests = digests as? [SdJwtDigest] else { throw SdJWSDecoderError.invalidDigests }
    guard
      digests.uniqued().count == digests.count,
      seenDigests.intersection(digests).isEmpty
    else {
      throw SdJWSDecoderError.duplicatedDigest
    }
    seenDigests.formUnion(digests)
    return digests
  }

  private func resolveDisclosure(
    _ disclosure: String,
    value: Any,
    unresolvedDisclosureMap: inout [SdJwtDigest: Disclosure],
    seenDigests: inout Set<SdJwtDigest>,
    path: ClaimsPathPointer,
    disclosures: inout [SdJWTDisclosure],
    depth: Int) throws
    -> Any
  {
    var disclosedPaths = [ClaimsPathPointer]()
    let resolved = try resolveDigestsWithDisclosures(
      from: value,
      unresolvedDisclosureMap: &unresolvedDisclosureMap,
      seenDigests: &seenDigests,
      path: path,
      disclosures: &disclosures,
      recordClaim: { disclosedPaths.append($0) },
      depth: depth)
    disclosures.append(SdJWTDisclosure(path: path, disclosedPaths: disclosedPaths, disclosure: disclosure))
    return resolved
  }

  private func resolveDigestsWithDisclosures(
    array: [Any],
    unresolvedDisclosureMap: inout [SdJwtDigest: Disclosure],
    seenDigests: inout Set<SdJwtDigest>,
    path: ClaimsPathPointer,
    disclosures: inout [SdJWTDisclosure],
    recordClaim: ((ClaimsPathPointer) -> Void)?,
    depth: Int) throws
    -> [Any]
  {
    guard depth <= Self.maximumResolvedDepth else { throw SdJWSDecoderError.maximumNestingDepthExceeded }
    var index = 0
    return try array.compactMap { element in
      let elementPath: ClaimsPathPointer = path + [.index(index)]
      if let digest = try getArrayDigest(from: element) {
        guard !seenDigests.contains(digest) else { throw SdJWSDecoderError.duplicatedDigest }
        seenDigests.insert(digest)
        guard let disclosureElement = unresolvedDisclosureMap[digest] else { return nil } // ignore decoys
        unresolvedDisclosureMap.removeValue(forKey: digest)
        guard case .array(let value, let disclosure) = disclosureElement else { throw SdJWSDecoderError.invalidDisclosure }
        index += 1
        return try resolveDisclosure(
          disclosure,
          value: value,
          unresolvedDisclosureMap: &unresolvedDisclosureMap,
          seenDigests: &seenDigests,
          path: elementPath,
          disclosures: &disclosures,
          depth: depth + 1)
      }
      index += 1
      return try resolveDigestsWithDisclosures(
        from: element,
        unresolvedDisclosureMap: &unresolvedDisclosureMap,
        seenDigests: &seenDigests,
        path: elementPath,
        disclosures: &disclosures,
        recordClaim: recordClaim,
        depth: depth + 1)
    }
  }

  private func getArrayDigest(from element: Any) throws -> String? {
    guard
      let dictionary = element as? JSON,
      dictionary.keys.map({ $0 }) == [JsonKey.arrayDigest.rawValue]
    else { return nil }
    guard let digest = dictionary[JsonKey.arrayDigest.rawValue] as? SdJwtDigest else {
      throw SdJWSDecoderError.invalidDigests
    }
    return digest
  }

  private func decodePayload<T: Decodable>(_ type: T.Type, from resolvedPayload: JSON) throws -> T {
    let decoder = JSONDecoder(dateDecodingStrategy: dateDecodingStrategy)
    let payloadData = try JSONSerialization.data(withJSONObject: resolvedPayload)
    return try decoder.decode(T.self, from: payloadData)
  }
}

// MARK: SdJWSDecoder.Disclosure

extension SdJWSDecoder {
  private enum Disclosure {
    case keyed(key: String, value: Any, disclosure: String)
    case array(value: Any, disclosure: String)
  }
}
