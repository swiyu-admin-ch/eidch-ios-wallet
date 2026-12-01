import FactoryKit
import Foundation

public class OnboardingContext {

  var pincode: String?
  weak var pinCodeDelegate: PinCodeDelegate?
  var analyticsOptIn = false
}
