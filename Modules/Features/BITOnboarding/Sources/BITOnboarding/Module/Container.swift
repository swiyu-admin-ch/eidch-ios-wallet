import BITLocalAuthentication
import BITSettings
import FactoryKit
import LocalAuthentication

@MainActor
extension Container {

  var pinCodeInformationViewModel: Factory<PinCodeInformationViewModel> {
    self { PinCodeInformationViewModel() }
  }

  var pinCodeConfirmationViewModel: Factory<PinCodeConfirmationViewModel> {
    self { PinCodeConfirmationViewModel() }
  }

  var pinCodeViewModel: Factory<PinCodeViewModel> {
    self { PinCodeViewModel() }
  }

  var privacyPermissionViewModel: Factory<PrivacyPermissionViewModel> {
    self { PrivacyPermissionViewModel() }
  }

  var biometricsViewModel: Factory<BiometricsViewModel> {
    self { BiometricsViewModel() }
  }

  var setupViewModel: Factory<SetupViewModel> {
    self { SetupViewModel() }
  }

  var internalLAContext: Factory<LAContextProtocol> {
    self { LAContext() }
  }
}

extension Container {

  // MARK: Public

  public var onboardingContext: Factory<OnboardingContext> {
    self { OnboardingContext() }.shared
  }

  // MARK: Internal

  var autoHideErrorDelay: Factory<Double> {
    self { 5 }
  }
}
