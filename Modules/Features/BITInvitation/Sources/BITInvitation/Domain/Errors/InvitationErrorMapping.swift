import BITNetworking
import BITOpenID
import Foundation
import Spyable

// MARK: - InvitationErrorMapping

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol InvitationErrorMapping {
  func callAsFunction(_ error: Error) -> Error
}

// MARK: - InvitationErrorMapper

struct InvitationErrorMapper: InvitationErrorMapping {

  func callAsFunction(_ error: Error) -> Error {
    if let invitationError = error as? InvitationError {
      return invitationError
    }

    if let openIdError = error as? OpenID4VCIRepositoryError {
      switch openIdError {
      case .invalidCredential:
        return InvitationError.validationFailed
      case
        .expiredAccessToken,
        .insufficientScope,
        .invalidClient,
        .invalidDPoPProof,
        .invalidGrant,
        .invalidRequest,
        .invalidScope,
        .invalidToken,
        .unauthorizedClient,
        .unsupportedGrantType,
        .useDPoPNonce:
        return InvitationError.oAuth(openIdError)
      case .invalidTransactionCode(let errorCode):
        return InvitationError.invalidTransactionCode(errorCode)
      case
        .credentialRequestDenied,
        .invalidCredentialRequest,
        .invalidEncryptionParameters,
        .invalidNonce,
        .invalidProof,
        .invalidTransactionId,
        .unknownCredentialConfiguration,
        .unknownCredentialIdentifier:
        return InvitationError.credentialRequest(openIdError)
      case
        .invalidCredentialIssuerMetadataJWT,
        .invalidOpenIdConfigurationJWT,
        .missingDeferredCredentialEndpoint,
        .missingImmediateCredentialData,
        .unencryptedCredentialResponse,
        .unsupportedCredentialStatusCode:
        return InvitationError.invalidQRCode(openIdError)
      }
    }

    if let networkError = error as? NetworkError {
      switch networkError.status {
      case .noConnection,
           .timeout:
        return InvitationError.noConnection
      default:
        return InvitationError.invalidQRCode(networkError)
      }
    }

    if let fetchError = error as? FetchAnyVerifiableCredentialError {
      switch fetchError {
      case .expiredInvitation:
        return InvitationError.expiredInvitation
      case .unknownIssuer:
        return InvitationError.unknownIssuer
      case .validationFailed:
        return InvitationError.validationFailed
      case .credentialEndpointCreationError,
           .invalidVcSchema:
        return InvitationError.invalidQRCode(fetchError)
      }
    }

    if let decodingError = error as? AuthorizationRequestDecodingError {
      return InvitationError.invalidAuthorizationRequest(decodingError.code)
    }

    if let fetchError = error as? FetchAuthorizationRequestUseCaseError {
      switch fetchError {
      case .invalidUrl:
        return InvitationError.invalidQRCode(fetchError)
      case .invalidRequest(let errorCode, _):
        return InvitationError.invalidAuthorizationRequest(errorCode)
      case .transactionDataNotSupported(let errorCode, _):
        return InvitationError.transactionDataNotSupported(errorCode)
      case .unverifiedActor:
        return InvitationError.unverifiedActor
      case .unknownRegistry:
        return InvitationError.unknownRegistry
      case .expired:
        return InvitationError.expiredAuthorizationRequest
      case .notFound:
        return InvitationError.notFoundAuthorizationRequest
      case .noInternetConnection:
        return InvitationError.noConnection
      }
    }

    if let proximityError = error as? StartProximityEngagementUseCaseError {
      switch proximityError {
      case .invalidRequest(let errorCode):
        return InvitationError.invalidAuthorizationRequest(errorCode)
      case .transactionDataNotSupported(let errorCode):
        return InvitationError.transactionDataNotSupported(errorCode)
      case .unknownRegistry:
        return InvitationError.unknownRegistry
      case .expired:
        return InvitationError.expiredAuthorizationRequest
      case .notFound:
        return InvitationError.notFoundAuthorizationRequest
      case .noInternetConnection:
        return InvitationError.noConnection
      }
    }

    if let governanceError = error as? GovernanceError {
      switch governanceError {
      case .unverifiedActor:
        return InvitationError.unverifiedActor
      case .unknownRegistry:
        return InvitationError.unknownRegistry
      case .unauthorizedIssuance:
        return InvitationError.unauthorizedIssuance
      default:
        break
      }
    }

    if let presentationResponseError = error as? PresentationResponseValidationError {
      switch presentationResponseError {
      case .invalidRedirectUri: return InvitationError.invalidRedirectUri
      }
    }

    return InvitationError.invalidQRCode(error)
  }
}
