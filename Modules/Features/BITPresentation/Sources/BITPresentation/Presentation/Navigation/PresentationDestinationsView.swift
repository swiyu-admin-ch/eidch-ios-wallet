import BITCredential
import FactoryKit
import SwiftUI

struct PresentationDestinationsView: View {

  // MARK: Lifecycle

  init(destination: PresentationDestinations) {
    self.destination = destination
  }

  // MARK: Internal

  var body: some View {
    switch destination {
    case .noCompatibleCredential(let context):
      NoCompatibleCredentialView(context: context)
    case .compatibleCredentials(let context):
      CompatibleCredentialView(context: context)
    case .unregisteredRequest(let context):
      UnregisteredRequestView(context: context)
    case .requestReview(let context):
      PresentationRequestReviewView(context: context)
    case .actorInformation(let actorInformation):
      ActorInformationView(actorInformation: actorInformation)
    case .claimInformation(let isSensitive, let claimName):
      ClaimInformationView(isSensitive: isSensitive, claimName: claimName)
    case .error(let dataset, let presentationResponse):
      PresentationErrorView(dataset: dataset, presentationResponse: presentationResponse)
    case .result(let state, let context):
      PresentationResultView(state: state, context: context)
    case .external(let externalDestination):
      presentationExternalViewProvider?.view(for: externalDestination)
    case .start(let context):
      if context.compatibleCredentials.isEmpty {
        NoCompatibleCredentialView(context: context)
      } else if context.compatibleCredentials.count > 1 {
        CompatibleCredentialView(context: context)
      } else if !context.hasVerifiedQuery {
        UnregisteredRequestView(context: context)
      } else {
        PresentationRequestReviewView(context: context)
      }
    }
  }

  // MARK: Private

  private let destination: PresentationDestinations

  @Injected(\.presentationExternalViewProvider) private var presentationExternalViewProvider
}
