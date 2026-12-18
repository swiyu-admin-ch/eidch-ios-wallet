import BITClaimsPathPointer
import BITCore
import BITCrypto
import BITJWT
import FactoryKit
import Foundation

// MARK: - SdJWS

// https://www.ietf.org/archive/id/draft-ietf-oauth-selective-disclosure-jwt-12.html

open class SdJWS<T: JWT>: JWS<T> {

  // MARK: Lifecycle

  public init(
    jws: JWS<T>,
    payload: T,
    resolvedJSON: JSON,
    rawSdJWS: String,
    digestAlgorithm: SdJwtDigestAlgorithm = .sha256,
    disclosures: [SdJWTDisclosure],
    rawKeyBinding: String?,
    keyIdentifierDid: String)
  {
    resolvedPayload = payload
    self.resolvedJSON = resolvedJSON
    self.rawSdJWS = rawSdJWS
    self.digestAlgorithm = digestAlgorithm
    self.disclosures = disclosures
    self.rawKeyBinding = rawKeyBinding
    self.keyIdentifierDid = keyIdentifierDid
    super.init(payload: jws.payload, rawPayload: jws.rawPayload, rawJWS: jws.rawJWS, header: jws.header)
  }

  // MARK: Public

  /// The payload after resolving the digests using the disclosures. This includes all JWT claims (registered, public & private) and disclosable claims.
  public let resolvedPayload: T

  /// The payload as JSON after resolving the digests using the disclosures. This includes all JWT claims (registered, public & private) and disclosable claims.
  public let resolvedJSON: JSON

  /// The raw string of the SdJWS
  public let rawSdJWS: String

  /// The digest algorithm declared by `_sd_alg`, or sha-256 not explicitly declared
  public let digestAlgorithm: SdJwtDigestAlgorithm

  /// The decoded disclosures of the SD-JWT
  public let disclosures: [SdJWTDisclosure]
  public let rawKeyBinding: String?

  /// The resolved DID from the `kid` claim of the JWS
  public let keyIdentifierDid: String

  public func createSelectiveDisclosure(for paths: [ClaimsPathPointer]) -> String {
    let disclosures = findDisclosures(for: paths)
    let rawDisclosures = disclosures.map(\.disclosure).joined(separator: SdJWSDecoder.sdJWTSeparator)
    let sdJws = rawJWS + SdJWSDecoder.sdJWTSeparator + rawDisclosures + (rawDisclosures.isEmpty ? "" : SdJWSDecoder.sdJWTSeparator)
    if let rawKeyBinding {
      return sdJws + rawKeyBinding
    }
    return sdJws
  }

  public func getPresentingPaths(for paths: [ClaimsPathPointer]) -> [ClaimsPathPointer] {
    findDisclosures(for: paths).flatMap(\.disclosedPaths)
  }

  // MARK: Private

  private func findDisclosures(for paths: [ClaimsPathPointer]) -> [SdJWTDisclosure] {
    let requiredPaths = requiredDisclosurePaths(for: paths)
    return disclosures.compactMap { disclosure in
      guard requiredPaths.contains(disclosure.path) else { return nil }
      return disclosure
    }
  }

  private func requiredDisclosurePaths(for paths: [ClaimsPathPointer]) -> Set<ClaimsPathPointer> {
    var requiredPaths = Set<ClaimsPathPointer>()
    for disclosure in disclosures {
      let isRequested = paths.contains { request in
        request.pointsAtSetOf(disclosure.path) || disclosure.disclosedPaths.contains { request.pointsAtSetOf($0) }
      }
      guard isRequested else { continue }

      var path = disclosure.path
      while !path.isEmpty, requiredPaths.insert(path).inserted {
        path.removeLast()
      }
    }
    return requiredPaths
  }
}

// MARK: Equatable

extension SdJWS {

  public static func == (lhs: SdJWS, rhs: SdJWS) -> Bool {
    lhs as JWS == rhs as JWS &&
      lhs.resolvedPayload == rhs.resolvedPayload &&
      lhs.resolvedJSON.keys == rhs.resolvedJSON.keys &&
      lhs.rawSdJWS == rhs.rawSdJWS &&
      lhs.digestAlgorithm == rhs.digestAlgorithm &&
      lhs.disclosures == rhs.disclosures &&
      lhs.rawKeyBinding == rhs.rawKeyBinding
  }
}
