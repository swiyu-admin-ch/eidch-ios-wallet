import BITCore
import BITL10n
import FactoryKit
import Foundation

// MARK: - TechnicalInfoViewModel

@MainActor
@Observable
final class TechnicalInfoViewModel: ViewModel {

  // MARK: Internal

  private(set) var nfc = ""
  private(set) var osVersion = ""
  private(set) var shareText = ""
  private(set) var appVersion = ""
  private(set) var biometrics = ""
  private(set) var deviceModel = ""
  private(set) var activityList = ""
  private(set) var diagnosticData = ""
  private(set) var hardwareKeyStorage = ""

  func onAppear() {
    do {
      try updateTechnicalInfo(getTechnicalInfoUseCase())
    } catch {
      log(error)
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.getTechnicalInfoUseCase) private var getTechnicalInfoUseCase: GetTechnicalInfoUseCaseProtocol

  private func updateTechnicalInfo(_ info: TechnicalInfo) {
    appVersion = info.versionText
    deviceModel = info.deviceModel
    osVersion = info.osVersion
    hardwareKeyStorage = info.hardwareKeyStorageText
    nfc = info.nfcText
    diagnosticData = info.diagnosticDataText
    biometrics = info.biometricsText
    activityList = info.activityListText
    shareText = info.supportText
  }
}

// MARK: - TechnicalInfo

extension TechnicalInfo {

  // MARK: Fileprivate

  fileprivate var versionText: String {
    "\(appVersion) (\(buildNumber))"
  }

  fileprivate var hardwareKeyStorageText: String {
    isSecureEnclaveAvailable ? L10n.settingsTechnicalInfoKeyStorageSecureEnclave : L10n.settingsTechnicalInfoNotAvailable
  }

  fileprivate var nfcText: String {
    isNFCAvailable ? L10n.settingsTechnicalInfoAvailable : L10n.settingsTechnicalInfoNotAvailable
  }

  fileprivate var diagnosticDataText: String {
    enabledText(isAnalyticsEnabled)
  }

  fileprivate var activityListText: String {
    enabledText(isActivityHistoryEnabled)
  }

  fileprivate var biometricsText: String {
    switch biometricState {
    case .enabled: L10n.settingsTechnicalInfoEnabled
    case .disabled: L10n.settingsTechnicalInfoBiometricsNotSetUpInApp
    case .declined: L10n.settingsTechnicalInfoBiometricsDeactivated
    case .notEnrolled: L10n.settingsTechnicalInfoBiometricsNotEnrolled
    }
  }

  fileprivate var supportText: String {
    [
      "\(L10n.settingsTechnicalInfoAppVersionTitle): \(versionText)",
      "\(L10n.settingsTechnicalInfoModelTitle): \(deviceModel)",
      "\(L10n.settingsTechnicalInfoOsTitle): \(osVersion)",
      "\(L10n.settingsTechnicalInfoKeyStorageTitle): \(hardwareKeyStorageText)",
      "\(L10n.settingsTechnicalInfoNfcTitle): \(nfcText)",
      "\(L10n.settingsTechnicalInfoDiagnosticDataTitle): \(diagnosticDataText)",
      "\(L10n.settingsTechnicalInfoBiometricsTitle): \(biometricsText)",
      "\(L10n.settingsTechnicalInfoActivityListTitle): \(activityListText)",
    ].joined(separator: "\n")
  }

  // MARK: Private

  private func enabledText(_ isEnabled: Bool) -> String {
    isEnabled ? L10n.settingsTechnicalInfoEnabled : L10n.settingsTechnicalInfoDisabled
  }
}
