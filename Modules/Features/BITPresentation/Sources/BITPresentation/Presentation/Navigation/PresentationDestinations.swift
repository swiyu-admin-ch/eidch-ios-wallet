import BITCredential
import BITOpenID
import BITTheming
import NavigatorUI
import SwiftUI

public enum PresentationDestinations: NavigationDestination {
  case noCompatibleCredential(AuthorizationRequestContext)
  case compatibleCredentials(AuthorizationRequestContext)
  case unregisteredRequest(AuthorizationRequestContext)
  case requestReview(AuthorizationRequestContext)
  case actorInformation(ActorInformation)
  case claimInformation(isSensitive: Bool, claimName: String)
  case error(ErrorDataset, PresentationResponse?)
  case result(PresentationResult, AuthorizationRequestContext)
  case start(AuthorizationRequestContext)
  case external(PresentationExternalDestinations)

  // MARK: Public

  public var method: NavigationMethod {
    switch self {
    case .compatibleCredentials,
         .error,
         .external,
         .noCompatibleCredential,
         .requestReview,
         .result,
         .start,
         .unregisteredRequest:
      .push
    case .actorInformation,
         .claimInformation:
      .managedSheet
    }
  }

  public var body: some View {
    PresentationDestinationsView(destination: self)
  }
}
