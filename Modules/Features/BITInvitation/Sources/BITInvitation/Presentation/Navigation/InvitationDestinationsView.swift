import BITCredential
import BITTheming
import FactoryKit
import SwiftUI

struct InvitationDestinationsView: View {

  // MARK: Lifecycle

  init(destination: InvitationDestinations) {
    self.destination = destination
  }

  // MARK: Internal

  var body: some View {
    switch destination {
    case .loading(let url, let origin):
      InvitationProcessingView(url: url, origin: origin)
    case .loadingError(let dataset, let onClose, let presentationResponse):
      InvitationErrorView(
        dataset: dataset,
        presentationResponse: presentationResponse,
        onClose: { onClose(Void()) })
    case .offerError(let dataset, let onClose, let presentationResponse):
      InvitationErrorView(
        dataset: dataset,
        presentationResponse: presentationResponse,
        onClose: { onClose(Void()) })
    case .external(let externalDestination):
      invitationExternalViewProvider?.view(for: externalDestination)
    case .offer(let credential):
      CredentialOfferView(credential: credential)
    case .transactionCode(let context, let transactionCode, let onCompletion):
      TransactionCodeView(context: context, transactionCode: transactionCode, onCompletion: onCompletion)
    case .actorInformation(let actorInformation):
      ActorInformationView(actorInformation: actorInformation)
    case .scan(let tab):
      InvitationContainerView(tab: tab)
    case .betaId:
      BetaIdView()
    }
  }

  // MARK: Private

  @Injected(\.invitationExternalViewProvider) private var invitationExternalViewProvider

  private let destination: InvitationDestinations
}
