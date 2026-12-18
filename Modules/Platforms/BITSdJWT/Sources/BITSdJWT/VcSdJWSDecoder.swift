import BITCore
import BITJWT
import Foundation

// MARK: - VcSdJWSDecoderError

enum VcSdJWSDecoderError: String, AppError {
  case unregisteredNonSelectivelyDisclosableClaimFound = "VJ400"

  var failureReason: String? {
    switch self {
    case .unregisteredNonSelectivelyDisclosableClaimFound: "SD-JWT VC contains an unregistered non-selectively disclosable claim"
    }
  }
}

// MARK: - VcSdJWSDecoderProtocol

public protocol VcSdJWSDecoderProtocol: Sendable {
  func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> SdJWS<T>
  func decodeVerified<T: JWT>(_ type: T.Type, from data: Data) async throws -> SdJWS<T>
}

// MARK: - VcSdJWSDecoder

public struct VcSdJWSDecoder: VcSdJWSDecoderProtocol {

  // MARK: Lifecycle

  public init(sdJwsDecoder: SdJWSDecoderProtocol = SdJWSDecoder(nonSelectivelyDisclosableClaims: nonSelectivelyDisclosableClaims)) {
    self.sdJwsDecoder = sdJwsDecoder
  }

  // MARK: Public

  public static let nonSelectivelyDisclosableClaims = [
    "iss", "nbf", "exp", "iat", "cnf", "status",
    "_sd", "_sd_alg",
    "vct", "vct#integrity", "vct_metadata_uri", "vct_metadata_uri#integrity",
  ]

  public func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> SdJWS<T> {
    let sdJws = try sdJwsDecoder.decode(type, from: data)
    return try validateClaims(in: sdJws)
  }

  public func decodeVerified<T: JWT>(_ type: T.Type, from data: Data) async throws -> SdJWS<T> {
    let sdJws = try await sdJwsDecoder.decodeVerified(type, from: data)
    return try validateClaims(in: sdJws)
  }

  // MARK: Private

  private let sdJwsDecoder: SdJWSDecoderProtocol

  private func validateClaims<T: JWT>(in vcSdJws: SdJWS<T>) throws -> SdJWS<T> {
    let payloadData = Data(vcSdJws.rawPayload.utf8)
    guard
      let payload = try JSONSerialization.jsonObject(with: payloadData) as? JSON,
      payload.keys.allSatisfy({ Self.nonSelectivelyDisclosableClaims.contains($0) })
    else {
      throw VcSdJWSDecoderError.unregisteredNonSelectivelyDisclosableClaimFound
    }
    return vcSdJws
  }
}
