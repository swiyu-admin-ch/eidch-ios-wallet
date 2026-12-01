import BITCore
import BITL10n
import FactoryKit
import Foundation
import UIKit

@MainActor
@Observable
class VersionEnforcementViewModel: ViewModel {

  // MARK: Lifecycle

  init(router: VersionEnforcementRouterRoutes = Container.shared.versionEnforcementRouter(), versionEnforcement: VersionEnforcement, delegate: VersionEnforcementDelegate) {
    self.router = router
    self.versionEnforcement = versionEnforcement
    self.delegate = delegate
    super.init()
  }

  // MARK: Internal

  var enforcementType: VersionEnforcementType {
    versionEnforcement.type
  }

  var message: VersionEnforcement.Message? {
    versionEnforcement.messages.findDisplayWithFallback()
  }

  func dismissToHomeScreen() {
    router.close(onComplete: delegate?.didDismissVersionEnforcement)
  }

  // MARK: Private

  private let router: VersionEnforcementRouterRoutes
  private let versionEnforcement: VersionEnforcement

  private weak var delegate: VersionEnforcementDelegate?
}
