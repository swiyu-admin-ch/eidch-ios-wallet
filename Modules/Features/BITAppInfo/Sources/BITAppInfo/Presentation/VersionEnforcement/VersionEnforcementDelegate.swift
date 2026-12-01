import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol VersionEnforcementDelegate: AnyObject {
  func didDismissVersionEnforcement()
}
