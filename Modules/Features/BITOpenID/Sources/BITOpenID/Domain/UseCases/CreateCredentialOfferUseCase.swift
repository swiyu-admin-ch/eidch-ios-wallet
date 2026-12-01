import BITCore
import Foundation
import Spyable

// MARK: - CreateCredentialOfferUseCaseProtocol

@Spyable
public protocol CreateCredentialOfferUseCaseProtocol: Sendable {
  func callAsFunction(url: URL) throws -> CredentialOffer
}

// MARK: - CreateCredentialOfferUseCaseError

enum CreateCredentialOfferUseCaseError: String, AppError {
  case missingExpectedOfferParameter = "CO400"
  case cannotDecodeParameter = "CO300"

  var failureReason: String? {
    switch self {
    case .missingExpectedOfferParameter: "Credential offer URL is missing the credential_offer parameter"
    case .cannotDecodeParameter: "Credential offer parameter cannot be decoded"
    }
  }
}

// MARK: - CreateCredentialOfferUseCase

struct CreateCredentialOfferUseCase: CreateCredentialOfferUseCaseProtocol {

  func callAsFunction(url: URL) throws -> CredentialOffer {
    guard let credentialEncodedParameter = url.queryParameters?["credential_offer"] else {
      throw CreateCredentialOfferUseCaseError.missingExpectedOfferParameter
    }

    guard let rawInvitation = credentialEncodedParameter.removingPercentEncoding else {
      throw CreateCredentialOfferUseCaseError.cannotDecodeParameter
    }

    let credentialInvitation = rawInvitation.replacingOccurrences(of: "+", with: "")

    return try JSONDecoder().decode(CredentialOffer.self, from: Data(credentialInvitation.utf8))
  }
}
