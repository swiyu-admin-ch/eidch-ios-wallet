import BITAppInfo
import BITCore
import BITNavigation
import FactoryKit
import Foundation
import UIKit

// MARK: - LoginRouterRoutes

@MainActor
public protocol LoginRouterRoutes: ClosableRoutes, LoginRoutes, VersionEnforcementRoutes, ExternalRoutes {}

// MARK: - LoginRouter

final public class LoginRouter: Router<UIViewController>, LoginRouterRoutes, ExternalRoutes {}
