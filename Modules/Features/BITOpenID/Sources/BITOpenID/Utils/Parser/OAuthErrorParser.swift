import BITNetworking
import Foundation
import Spyable

// MARK: - OAuthErrorParserProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol OAuthErrorParserProtocol: Sendable {
  func parse(_ error: Error) -> Error
}

// MARK: - OAuthErrorParser

struct OAuthErrorParser: OAuthErrorParserProtocol {

  // MARK: Internal

  func parse(_ error: Error) -> Error {
    guard let networkError = error as? NetworkError else {
      return error
    }

    switch networkError.status {
    case .badRequest,
         .invalidGrant,
         .unauthorized:
      guard
        let data = networkError.response?.data,
        let response = try? JSONDecoder().decode(TokenResponseError.self, from: data)
      else {
        return error
      }

      switch response.error {
      case .invalidRequest:
        return OpenID4VCIRepositoryError.invalidRequest(response.error.rawValue)
      case .unauthorizedClient:
        return OpenID4VCIRepositoryError.unauthorizedClient(response.error.rawValue)
      case .invalidScope:
        return OpenID4VCIRepositoryError.invalidScope(response.error.rawValue)
      case .invalidClient:
        return OpenID4VCIRepositoryError.invalidClient(response.error.rawValue)
      case .invalidGrant:
        return OpenID4VCIRepositoryError.invalidGrant(response.error.rawValue)
      case .unsupportedGrantType:
        return OpenID4VCIRepositoryError.unsupportedGrantType(response.error.rawValue)
      case .invalidDPoPProof:
        return OpenID4VCIRepositoryError.invalidDPoPProof(response.error.rawValue)
      case .useDPoPNonce:
        let dpopNonce = networkError.response?.response?.value(forHTTPHeaderField: Self.dpopNonceHeaderField)
        return OpenID4VCIRepositoryError.useDPoPNonce(response.error.rawValue, dpopNonce)
      case .invalidTransactionCode:
        return OpenID4VCIRepositoryError.invalidTransactionCode(response.error.rawValue)
      }

    default:
      return error
    }
  }

  // MARK: Private

  private static let dpopNonceHeaderField = "DPoP-Nonce"

}
