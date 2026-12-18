// swiftlint:disable implicitly_unwrapped_optional
import BITL10n
import FactoryKit
import Testing
@testable import BITAnalytics
@testable import BITAppAuth
@testable import BITSettings

@MainActor
@Suite(.container)
struct TechnicalInfoViewModelTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    viewModel = TechnicalInfoViewModel()
  }

  // MARK: Internal

  @Test
  func initialState() {
    #expect(viewModel.appVersion.isEmpty)
    #expect(viewModel.osVersion.isEmpty)
    #expect(viewModel.shareText.isEmpty)
    #expect(getTechnicalInfoUseCase.callAsFunctionCallsCount == 0)
  }

  @Test
  func onAppear_success_mapsInfo() {
    getTechnicalInfoUseCase.callAsFunctionReturnValue = technicalInfo()

    viewModel.onAppear()

    #expect(viewModel.appVersion == "1.2.3 (45)")
    #expect(viewModel.deviceModel == "iPhone")
    #expect(viewModel.osVersion == "18.0")
    #expect(viewModel.hardwareKeyStorage == L10n.settingsTechnicalInfoKeyStorageSecureEnclave)
    #expect(viewModel.nfc == L10n.settingsTechnicalInfoAvailable)
    #expect(viewModel.diagnosticData == L10n.settingsTechnicalInfoDisabled)
    #expect(viewModel.biometrics == L10n.settingsTechnicalInfoEnabled)
    #expect(viewModel.activityList == L10n.settingsTechnicalInfoEnabled)
    #expect(!analytics.logErrorEventCalled)
  }

  @Test
  func onAppear_success_buildsShareText() {
    getTechnicalInfoUseCase.callAsFunctionReturnValue = technicalInfo()

    viewModel.onAppear()

    #expect(viewModel.shareText == [
      "\(L10n.settingsTechnicalInfoAppVersionTitle): 1.2.3 (45)",
      "\(L10n.settingsTechnicalInfoModelTitle): iPhone",
      "\(L10n.settingsTechnicalInfoOsTitle): 18.0",
      "\(L10n.settingsTechnicalInfoKeyStorageTitle): \(L10n.settingsTechnicalInfoKeyStorageSecureEnclave)",
      "\(L10n.settingsTechnicalInfoNfcTitle): \(L10n.settingsTechnicalInfoAvailable)",
      "\(L10n.settingsTechnicalInfoDiagnosticDataTitle): \(L10n.settingsTechnicalInfoDisabled)",
      "\(L10n.settingsTechnicalInfoBiometricsTitle): \(L10n.settingsTechnicalInfoEnabled)",
      "\(L10n.settingsTechnicalInfoActivityListTitle): \(L10n.settingsTechnicalInfoEnabled)",
    ].joined(separator: "\n"))
  }

  @Test(arguments: [
    (BiometricState.enabled, L10n.settingsTechnicalInfoEnabled),
    (.disabled, L10n.settingsTechnicalInfoBiometricsNotSetUpInApp),
    (.declined, L10n.settingsTechnicalInfoBiometricsDeactivated),
    (.notEnrolled, L10n.settingsTechnicalInfoBiometricsNotEnrolled),
  ])
  func onAppear_biometricState_mapsText(state: BiometricState, expected: String) {
    getTechnicalInfoUseCase.callAsFunctionReturnValue = technicalInfo(biometricState: state)

    viewModel.onAppear()

    #expect(viewModel.biometrics == expected)
    #expect(viewModel.shareText.contains("\(L10n.settingsTechnicalInfoBiometricsTitle): \(expected)"))
  }

  @Test
  func onAppear_calledTwice_refreshesInfo() {
    getTechnicalInfoUseCase.callAsFunctionReturnValue = technicalInfo(biometricState: .disabled)
    viewModel.onAppear()

    getTechnicalInfoUseCase.callAsFunctionReturnValue = technicalInfo(biometricState: .enabled)
    viewModel.onAppear()

    #expect(getTechnicalInfoUseCase.callAsFunctionCallsCount == 2)
    #expect(viewModel.biometrics == L10n.settingsTechnicalInfoEnabled)
  }

  @Test
  func onAppear_whenError_logsErrorAndKeepsValues() {
    getTechnicalInfoUseCase.callAsFunctionThrowableError = TechnicalInfoError.osVersionUnavailable

    viewModel.onAppear()

    #expect(viewModel.osVersion.isEmpty)
    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedInvocations[0].error() as? TechnicalInfoError == .osVersionUnavailable)
  }

  // MARK: Private

  private var getTechnicalInfoUseCase: GetTechnicalInfoUseCaseProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var viewModel: TechnicalInfoViewModel!

  private mutating func registerMocks() {
    let getTechnicalInfoUseCase = GetTechnicalInfoUseCaseProtocolSpy()
    let analytics = AnalyticsProtocolSpy()
    self.getTechnicalInfoUseCase = getTechnicalInfoUseCase
    self.analytics = analytics
    Container.shared.getTechnicalInfoUseCase.register { getTechnicalInfoUseCase }
    Container.shared.analytics.register { analytics }
  }

  private func technicalInfo(biometricState: BiometricState = .enabled) -> TechnicalInfo {
    TechnicalInfo(
      appVersion: "1.2.3",
      buildNumber: "45",
      deviceModel: "iPhone",
      osVersion: "18.0",
      isSecureEnclaveAvailable: true,
      isNFCAvailable: true,
      isAnalyticsEnabled: false,
      biometricState: biometricState,
      isActivityHistoryEnabled: true)
  }
}
