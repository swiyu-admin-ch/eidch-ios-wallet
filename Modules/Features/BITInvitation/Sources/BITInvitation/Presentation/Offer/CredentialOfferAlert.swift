import BITL10n

// MARK: - CredentialOfferAlert

enum CredentialOfferAlert: Equatable {
  case nonCompliantActor

  // MARK: Internal

  var title: String {
    switch self {
    case .nonCompliantActor:
      L10n.tkReceiveCredentialOfferNonCompliantActorWarningPrimary
    }
  }

  var message: String {
    switch self {
    case .nonCompliantActor:
      L10n.tkReceiveCredentialOfferNonCompliantActorWarningSecondary
    }
  }
}
