import BITNavigation
import FactoryKit
import Foundation
import Spyable

// MARK: - VersionEnforcementRoutes

@Spyable(behindPreprocessorFlag: "DEBUG")
@MainActor
public protocol VersionEnforcementRoutes {
  func versionEnforcement(_ versionEnforcement: VersionEnforcement, delegate: VersionEnforcementDelegate)
}

// MARK: - VersionEnforcementRoutes

extension VersionEnforcementRoutes where Self: RouterProtocol {

  @MainActor
  public func versionEnforcement(_ versionEnforcement: VersionEnforcement, delegate: VersionEnforcementDelegate) {
    let module = Container.shared.versionEnforcementModule((versionEnforcement, delegate))
    let style = ModalOpeningStyle(animatedWhenPresenting: true, modalPresentationStyle: .fullScreen)
    style.viewController = viewController
    module.router.current = style

    style.open(module.viewController)
  }
}
