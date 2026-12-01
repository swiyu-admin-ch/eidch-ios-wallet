import BITCore
import Foundation
import Spyable

// MARK: - CredentialOfferInvitationUrlValidatorProtocol

@Spyable
public protocol CredentialOfferInvitationUrlValidatorProtocol: Sendable {
  func validate(_ url: URL) throws
}

// MARK: - CredentialOfferInvitationUrlValidationError

enum CredentialOfferInvitationUrlValidationError: String, AppError {
  case missingUrlParameters = "CU400"
  case unexpectedScheme = "CU401"
  case missingExpectedOfferParameter = "CU402"

  var failureReason: String? {
    switch self {
    case .missingUrlParameters: "Credential offer URL is missing query parameters"
    case .unexpectedScheme: "Credential offer URL scheme is not supported"
    case .missingExpectedOfferParameter: "Credential offer URL is missing the credential_offer parameter"
    }
  }
}

// MARK: - CredentialOfferInvitationUrlValidator

struct CredentialOfferInvitationUrlValidator: CredentialOfferInvitationUrlValidatorProtocol {

  // MARK: Internal

  func validate(_ url: URL) throws {
    guard let scheme = url.scheme, InvitationType.credentialOfferSchemes.contains(scheme) else {
      throw CredentialOfferInvitationUrlValidationError.unexpectedScheme
    }

    guard let parameters = url.queryParameters else {
      throw CredentialOfferInvitationUrlValidationError.missingUrlParameters
    }

    guard parameters["credential_offer"] != nil else {
      throw CredentialOfferInvitationUrlValidationError.missingExpectedOfferParameter
    }
  }

}
