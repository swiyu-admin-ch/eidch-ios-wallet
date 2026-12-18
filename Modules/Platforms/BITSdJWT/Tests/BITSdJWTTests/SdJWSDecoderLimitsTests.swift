import BITCrypto
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITJWT
@testable import BITSdJWT

// MARK: - SdJWSDecoderLimitsTests

@Suite(.container)
struct SdJWSDecoderLimitsTests {

  // MARK: Lifecycle

  init() {
    let didResolverHelper = DidResolverHelperProtocolSpy()
    didResolverHelper.getDidFromReturnValue = resolvedDid
    Container.shared.didResolverHelper.register { didResolverHelper }

    decoder = SdJWSDecoder()
  }

  // MARK: Internal

  @Test
  func decode_nestedArrayDisclosures_resolvesClaims() throws {
    let data = try chainedData(depth: 4)
    let sdJWT = try decoder.decode(NestedDisclosureJWT.self, from: data)
    let claim = try #require(sdJWT.resolvedJSON[claimKey] as? [[[[String]]]])

    #expect(claim == [[[[terminalValue]]]])
  }

  @Test
  func decode_chainAtMaximumDepth_resolvesClaims() throws {
    let data = try chainedData(depth: SdJWSDecoder.maximumResolvedDepth)

    let sdJWT = try decoder.decode(NestedDisclosureJWT.self, from: data)

    #expect(sdJWT.disclosures.count == SdJWSDecoder.maximumResolvedDepth)
  }

  @Test
  func decode_chainAboveMaximumDepth_throwsMaximumNestingDepthExceeded() throws {
    let data = try chainedData(depth: SdJWSDecoder.maximumResolvedDepth + 1)

    #expect(throws: SdJWSDecoderError.maximumNestingDepthExceeded) {
      try decoder.decode(NestedDisclosureJWT.self, from: data)
    }
  }

  @Test
  func decode_disclosuresAtMaximumCount_throwsDigestNotFound() throws {
    let data = try jwsData(payload: [:], disclosures: unreferencedDisclosures(count: SdJWSDecoder.maximumDisclosureCount))

    #expect(throws: SdJWSDecoderError.digestNotFound) {
      try decoder.decode(NestedDisclosureJWT.self, from: data)
    }
  }

  @Test
  func decode_disclosuresAboveMaximumCount_throwsTooManyDisclosures() throws {
    let data = try jwsData(payload: [:], disclosures: unreferencedDisclosures(count: SdJWSDecoder.maximumDisclosureCount + 1))

    #expect(throws: SdJWSDecoderError.tooManyDisclosures) {
      try decoder.decode(NestedDisclosureJWT.self, from: data)
    }
  }

  // MARK: Private

  private let claimKey = "claim"
  private let digestAlgorithm = SdJwtDigestAlgorithm.sha256
  private let resolvedDid = "did:tdw:example"
  private let terminalValue = "end"

  private let decoder: SdJWSDecoder

  private func chainedData(depth: Int) throws -> Data {
    let arrayDisclosureCount = depth - 1
    var innerDisclosure = try encodedDisclosure(["salt_end", [terminalValue]])
    var innerDigest = try innerDisclosure.digest(algorithm: digestAlgorithm)
    var disclosures = [innerDisclosure]

    for index in 1..<arrayDisclosureCount {
      innerDisclosure = try encodedDisclosure(["salt_\(index)", [["...": innerDigest]]])
      innerDigest = try innerDisclosure.digest(algorithm: digestAlgorithm)
      disclosures.append(innerDisclosure)
    }

    let keyedDisclosure = try encodedDisclosure(["salt_key", claimKey, [["...": innerDigest]]])
    let payload: [String: Any] = try [
      "_sd": [keyedDisclosure.digest(algorithm: digestAlgorithm)],
      "_sd_alg": digestAlgorithm.rawValue,
    ]
    return try jwsData(payload: payload, disclosures: disclosures + [keyedDisclosure])
  }

  private func unreferencedDisclosures(count: Int) throws -> [String] {
    try (0..<count).map { index in
      try encodedDisclosure(["salt_\(index)", "key_\(index)", "value_\(index)"])
    }
  }

  private func encodedDisclosure(_ components: [Any]) throws -> String {
    try JSONSerialization.data(withJSONObject: components).base64URLEncodedString()
  }

  private func jwsData(payload: [String: Any], disclosures: [String]) throws -> Data {
    let header: [String: String] = ["alg": "ES512", "typ": NestedDisclosureJWT.tokenType]
    let headerSegment = try JSONSerialization.data(withJSONObject: header).base64URLEncodedString()
    let payloadSegment = try JSONSerialization.data(withJSONObject: payload).base64URLEncodedString()
    let signatureSegment = Data([0x01, 0x02]).base64URLEncodedString()
    return "\(headerSegment).\(payloadSegment).\(signatureSegment)".sdJWSData(with: disclosures)
  }
}

// MARK: - NestedDisclosureJWT

private struct NestedDisclosureJWT: JWT {

  static let tokenType = "nested-disclosure"

  var type: String? {
    Self.tokenType
  }

  var issuer: String? {
    nil
  }

  var audience: String? {
    nil
  }

  var subject: String? {
    nil
  }

  var issuedAt: Date? {
    nil
  }

  var expiredAt: Date? {
    nil
  }

  var activatedAt: Date? {
    nil
  }
}
