import BITCore
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - ParseInvitationUseCaseProtocol

@Spyable
@MainActor
protocol ParseInvitationUseCaseProtocol {
  func callAsFunction(url: URL) throws -> InvitationType
}

// MARK: - ParseInvitationUseCase

@MainActor
struct ParseInvitationUseCase: ParseInvitationUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(url: URL) throws -> InvitationType {
    guard let scheme = url.scheme else { throw ProcessInvitationUseCaseError.wrongScheme }

    if InvitationType.credentialOfferSchemes.contains(scheme) {
      try credentialOfferInvitationUrlValidator.validate(url)
      return try .credentialOffer(createCredentialOfferUseCase(url: url))
    }

    if InvitationType.presentationSchemes.contains(scheme) {
      return .presentation
    }

    if isProximityEnabled, InvitationType.proximityEngagementSchemes.contains(scheme) {
      return .proximityEngagement
    }

    throw ProcessInvitationUseCaseError.wrongScheme
  }

  // MARK: Private

  @Injected(\.isProximityEnabled) private var isProximityEnabled
  @Injected(\.credentialOfferInvitationUrlValidator) private var credentialOfferInvitationUrlValidator
  @Injected(\.createCredentialOfferUseCase) private var createCredentialOfferUseCase
}
