import BITCredential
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
  /// Context is given when this screen needs to decline on close, depending on flow may be already handled by previous screen
  case error(ErrorDataset, AuthorizationRequestContext?)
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
