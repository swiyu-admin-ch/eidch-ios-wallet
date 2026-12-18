import Combine
import CoreNFC
import CryptoKit
import FactoryKit
import FactoryTesting
import Testing
@testable import BITActivity
@testable import BITAppAuth
@testable import BITAppInfo
@testable import BITSettings
@testable import BITTestingCore

@Suite(.container)
struct GetTechnicalInfoUseCaseTests {

  // MARK: Lifecycle

  init() {
    let deviceInfoProvider = DeviceInfoProviderProtocolSpy()
    deviceInfoProvider.modelDescription = Self.modelDescription
    deviceInfoProvider.systemVersion = Version(Self.systemVersion)

    let getAppVersionUseCase = GetAppVersionUseCaseProtocolSpy()
    getAppVersionUseCase.callAsFunctionReturnValue = Version("1.2.3")

    let getBuildNumberUseCase = GetBuildNumberUseCaseProtocolSpy()
    getBuildNumberUseCase.callAsFunctionReturnValue = 45

    let getBiometricStateUseCase = GetBiometricStateUseCaseProtocolSpy()
    getBiometricStateUseCase.callAsFunctionReturnValue = .enabled

    let isAnalyticsEnabledUseCase = IsAnalyticsEnabledUseCaseProtocolSpy()
    isAnalyticsEnabledUseCase.callAsFunctionReturnValue = true

    let getActivityHistoryEnabledSubjectUseCase = GetActivityHistoryEnabledSubjectUseCaseProtocolSpy()
    getActivityHistoryEnabledSubjectUseCase.callAsFunctionReturnValue = CurrentValueSubject<Bool, Never>(true)

    Container.shared.deviceInfoProvider.register { deviceInfoProvider }
    Container.shared.getAppVersionUseCase.register { getAppVersionUseCase }
    Container.shared.getBuildNumberUseCase.register { getBuildNumberUseCase }
    Container.shared.getBiometricStateUseCase.register { getBiometricStateUseCase }
    Container.shared.isAnalyticsEnabledUseCase.register { isAnalyticsEnabledUseCase }
    Container.shared.getActivityHistoryEnabledSubjectUseCase.register { getActivityHistoryEnabledSubjectUseCase }

    self.deviceInfoProvider = deviceInfoProvider
    self.getAppVersionUseCase = getAppVersionUseCase
    self.getBuildNumberUseCase = getBuildNumberUseCase
    self.getBiometricStateUseCase = getBiometricStateUseCase
    self.isAnalyticsEnabledUseCase = isAnalyticsEnabledUseCase
    self.getActivityHistoryEnabledSubjectUseCase = getActivityHistoryEnabledSubjectUseCase
    useCase = GetTechnicalInfoUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsTechnicalInfo() throws {
    isAnalyticsEnabledUseCase.callAsFunctionReturnValue = false
    getBiometricStateUseCase.callAsFunctionReturnValue = .notEnrolled
    getActivityHistoryEnabledSubjectUseCase.callAsFunctionReturnValue = CurrentValueSubject<Bool, Never>(false)

    let info = try useCase()

    #expect(try info == TechnicalInfo(
      appVersion: "1.2.3",
      buildNumber: "45",
      deviceModel: Self.modelDescription,
      osVersion: Self.systemVersion,
      isSecureEnclaveAvailable: SecureEnclave.isAvailable,
      isNFCAvailable: NFCTagReaderSession.readingAvailable,
      isAnalyticsEnabled: false,
      biometricState: .notEnrolled,
      isActivityHistoryEnabled: false))
  }

  @Test
  func callAsFunction_whenSystemVersionUnavailable_throwsOsVersionUnavailable() {
    deviceInfoProvider.systemVersion = nil

    #expect(throws: TechnicalInfoError.osVersionUnavailable) {
      try useCase()
    }
  }

  @Test
  func callAsFunction_whenAppVersionThrows_rethrows() {
    getAppVersionUseCase.callAsFunctionThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      try useCase()
    }
  }

  @Test
  func callAsFunction_whenBuildNumberThrows_rethrows() {
    getBuildNumberUseCase.callAsFunctionThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      try useCase()
    }
  }

  // MARK: Private

  private static let systemVersion = "27.0"
  private static let modelDescription = "iPhone 99"

  private let deviceInfoProvider: DeviceInfoProviderProtocolSpy
  private let getAppVersionUseCase: GetAppVersionUseCaseProtocolSpy
  private let getBuildNumberUseCase: GetBuildNumberUseCaseProtocolSpy
  private let getBiometricStateUseCase: GetBiometricStateUseCaseProtocolSpy
  private let isAnalyticsEnabledUseCase: IsAnalyticsEnabledUseCaseProtocolSpy
  private let getActivityHistoryEnabledSubjectUseCase: GetActivityHistoryEnabledSubjectUseCaseProtocolSpy
  private let useCase: GetTechnicalInfoUseCase
}
