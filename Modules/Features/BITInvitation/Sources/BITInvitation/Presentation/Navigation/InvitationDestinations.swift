import BITCredential
import BITCredentialShared
import BITOpenID
import BITPresentation
import BITTheming
import NavigatorUI
import SwiftUI

// MARK: - InvitationDestinations

public enum InvitationDestinations: NavigationDestination {
  case loading(URL, origin: InvitationOrigin)
  case external(InvitationExternalDestinations)
  case offer(VerifiableCredential)
  case transactionCode(CredentialIssuanceContext, TransactionCode, Callback<TransactionCodeResult>)
  case actorInformation(ActorInformation)
  case scan(InvitationTab)
  case betaId
  case loadingError(ErrorDataset, Callback<Void>, PresentationResponse?)
  case offerError(ErrorDataset, Callback<Void>, PresentationResponse?)

  // MARK: Public

  public var method: NavigationMethod {
    switch self {
    case .actorInformation,
         .loading(_, origin: .deeplink),
         .offerError,
         .transactionCode:
      .managedSheet
    case .loadingError:
      .managedCover
    case .betaId,
         .external,
         .loading(_, origin: .scan),
         .offer,
         .scan:
      .push
    }
  }

  public var body: some View {
    InvitationDestinationsView(destination: self)
  }
}

// MARK: - InvitationOrigin

public enum InvitationOrigin: Hashable, Sendable {
  case scan
  case deeplink
}
