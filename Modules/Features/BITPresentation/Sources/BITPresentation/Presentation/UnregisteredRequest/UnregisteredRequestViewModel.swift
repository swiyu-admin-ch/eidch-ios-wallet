import BITCore
import BITNavigation
import Foundation
import NavigatorUI

// MARK: - UnregisteredRequestViewModel

@MainActor
@Observable
class UnregisteredRequestViewModel: ViewModel {

  // MARK: Lifecycle

  init(context: AuthorizationRequestContext) {
    self.context = context
  }

  // MARK: Internal

  var destination: PresentationDestinations?

  func proceed() {
    destination = .requestReview(context)
  }

  func cancel(_ navigator: Navigator) {
    navigator.returnToHomeSafely()
  }

  // MARK: Private

  private let context: AuthorizationRequestContext
}
