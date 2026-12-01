import BITAppAuth
import BITCore
import BITL10n
import BITTheming
import FactoryKit
import Foundation
import SwiftUI

// MARK: - SecuritySettingsViewModel

@MainActor
@Observable
final class SecuritySettingsViewModel: ViewModel {

  // MARK: Internal

  var biometricType = BiometricType.none
  var biometricState = BiometricState.disabled

  var toast: Toast?
  var isAnalyticsEnabled = false
  var isAnalyticsLoading = false
  var destination: SettingsDestinations?

  var isBiometricEnabled: Bool {
    biometricState == .enabled
  }

  var biometricItemDetail: String? {
    switch biometricState {
    case .disabled,
         .enabled: nil
    case .declined: L10n.tkSettingsSecurityPrivacySecurityDisableBiometricDetail(biometricType.text, biometricType.text)
    case .notEnrolled: L10n.tkSettingsSecurityPrivacySecurityNotEnrollBiometricDetail(biometricType.text, biometricType.text)
    }
  }

  var biometricItemType: SettingsItemType {
    switch biometricState {
    case .disabled,
         .enabled: .toggle(isOn: .constant(isBiometricEnabled)) {
        self.destination = .biometrics(self)
      }
    case .declined,
         .notEnrolled:
      .navigation(action: openSettings)
    }
  }

  func onAppear() {
    fetchBiometricStatus()
    fetchAnalyticsStatus()
  }

  @MainActor
  func updateAnalyticsStatus() async {
    isAnalyticsLoading = true
    let newStatus = !isAnalyticsEnabled
    await updateAnalyticsStatusUseCase(isAllowed: newStatus)

    isAnalyticsEnabled = newStatus
    isAnalyticsLoading = false
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.isAnalyticsEnabledUseCase) private var isAnalyticsEnabledUseCase: IsAnalyticsEnabledUseCaseProtocol
  @ObservationIgnored @Injected(\.updateAnalyticsStatusUseCase) private var updateAnalyticsStatusUseCase: UpdateAnalyticStatusUseCaseProtocol
  @ObservationIgnored @Injected(\.getBiometricTypeUseCase) private var getBiometricTypeUseCase: GetBiometricTypeUseCaseProtocol
  @ObservationIgnored @Injected(\.getBiometricStateUseCase) private var getBiometricStateUseCase: GetBiometricStateUseCaseProtocol
  @ObservationIgnored @Injected(\.applicationService) private var applicationService

  private func fetchBiometricStatus() {
    biometricState = getBiometricStateUseCase()
    biometricType = getBiometricTypeUseCase()
  }

  private func fetchAnalyticsStatus() {
    isAnalyticsEnabled = isAnalyticsEnabledUseCase()
  }

  private func openSettings() {
    Task {
      guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
        return
      }

      await applicationService.open(settingsUrl)
    }
  }
}

// MARK: ChangePinCodeDelegate

extension SecuritySettingsViewModel: ChangePinCodeDelegate {

  func didChangePinCode() {
    toast = Toast(L10n.settingsGeneralSecurityPrivacyChangePasswordSuccessfulBody)
  }
}

// MARK: BiometricChangeDelegate

extension SecuritySettingsViewModel: BiometricChangeDelegate {

  func didBiometricStatusChange(to isEnabled: Bool) {
    let biometricType = getBiometricTypeUseCase()
    let message = isEnabled ? L10n.settingsGeneralSecurityPrivacyBiometricsEnableSuccessfulBody(biometricType.text) : L10n.settingsGeneralSecurityPrivacyBiometricsDisableSuccessfulBody(biometricType.text)
    toast = Toast(message)
  }
}
