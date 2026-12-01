import BITCore
import BITNavigation
import FactoryKit
import Foundation
import Spyable
import UIKit

// MARK: - LoginRoutes

@Spyable(behindPreprocessorFlag: "DEBUG")
@MainActor
public protocol LoginRoutes {
  func login(animated: Bool)
}

@MainActor
extension LoginRoutes where Self: RouterProtocol {

  public func login(animated: Bool) {
    guard let topViewController = UIApplication.topViewController, !topViewController.className.contains("LoginHostingController") else {
      return
    }

    let module = Container.shared.loginModule()
    let style = ModalOpeningStyle(animatedWhenPresenting: animated, modalPresentationStyle: .fullScreen)
    module.router.current = style
    let viewController = module.viewController

    open(viewController, on: topViewController, as: style)
  }

  public func login() {
    login(animated: true)
  }

}
