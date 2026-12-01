import BITNetworking
import Foundation
import Spyable

// MARK: - OpenID4VCIErrorParserProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol OpenID4VCIErrorParserProtocol: Sendable {
  func parse(_ error: Error) -> Error
}

// MARK: - OpenID4VCIErrorParser

struct OpenID4VCIErrorParser: OpenID4VCIErrorParserProtocol {

  // MARK: Internal

  func parse(_ error: Error) -> Error {
    guard let networkError = error as? NetworkError else {
      return error
    }

    switch networkError.status {
    case .unauthorized:
      let dpopNonce = networkError.response?.response?.value(forHTTPHeaderField: Self.dpopNonceHeaderField)
      let wwwAuthenticate = networkError.response?.response?.value(forHTTPHeaderField: Self.wwwAuthenticateHeaderField)?
        .lowercased()
      if let wwwAuthenticate, wwwAuthenticate.contains(Self.useDPoPNonceError) {
        return OpenID4VCIRepositoryError.useDPoPNonce(Self.useDPoPNonceError, dpopNonce)
      }
      return OpenID4VCIRepositoryError.expiredAccessToken

    case .badRequest:
      guard
        let data = networkError.response?.data,
        let response = try? JSONDecoder().decode(CredentialResponseError.self, from: data)
      else {
        return error
      }

      switch response.error {
      case .credentialRequestDenied:
        return OpenID4VCIRepositoryError.invalidCredential
      case .invalidCredentialRequest:
        return OpenID4VCIRepositoryError.invalidCredentialRequest(response.error.rawValue)
      case .invalidEncryptionParameters:
        return OpenID4VCIRepositoryError.invalidEncryptionParameters(response.error.rawValue)
      case .invalidNonce:
        return OpenID4VCIRepositoryError.invalidNonce(response.error.rawValue)
      case .invalidProof:
        return OpenID4VCIRepositoryError.invalidProof(response.error.rawValue)
      case .unknownCredentialConfiguration:
        return OpenID4VCIRepositoryError.unknownCredentialConfiguration(response.error.rawValue)
      case .unknownCredentialIdentifier:
        return OpenID4VCIRepositoryError.unknownCredentialIdentifier(response.error.rawValue)
      case .invalidTransactionId:
        return OpenID4VCIRepositoryError.invalidTransactionId(response.error.rawValue)
      case .invalidRequest:
        return OpenID4VCIRepositoryError.invalidRequest(response.error.rawValue)
      case .invalidToken:
        return OpenID4VCIRepositoryError.expiredAccessToken
      case .insufficientScope:
        return OpenID4VCIRepositoryError.insufficientScope(response.error.rawValue)
      }

    default:
      return error
    }
  }

  // MARK: Private

  private static let dpopNonceHeaderField = "DPoP-Nonce"
  private static let useDPoPNonceError = "use_dpop_nonce"
  private static let wwwAuthenticateHeaderField = "WWW-Authenticate"

}
