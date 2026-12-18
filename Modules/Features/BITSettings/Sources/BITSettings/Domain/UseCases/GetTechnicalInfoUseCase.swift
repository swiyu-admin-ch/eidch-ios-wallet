import BITActivity
import BITAppAuth
import BITAppInfo
import BITCore
import CoreNFC
import CryptoKit
import FactoryKit
import Foundation
import Spyable

// MARK: - GetTechnicalInfoUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol GetTechnicalInfoUseCaseProtocol {
  func callAsFunction() throws -> TechnicalInfo
}

// MARK: - TechnicalInfoError

enum TechnicalInfoError: String, AppError {
  case osVersionUnavailable = "TI000"

  var failureReason: String? {
    switch self {
    case .osVersionUnavailable: "Device OS version could not be read"
    }
  }
}

// MARK: - GetTechnicalInfoUseCase

struct GetTechnicalInfoUseCase: GetTechnicalInfoUseCaseProtocol {

  // MARK: Internal

  func callAsFunction() throws -> TechnicalInfo {
    guard let osVersion = deviceInfoProvider.systemVersion else {
      throw TechnicalInfoError.osVersionUnavailable
    }

    return try TechnicalInfo(
      appVersion: getAppVersionUseCase().rawValue,
      buildNumber: String(getBuildNumberUseCase()),
      deviceModel: deviceInfoProvider.modelDescription,
      osVersion: osVersion.rawValue,
      isSecureEnclaveAvailable: SecureEnclave.isAvailable,
      isNFCAvailable: NFCTagReaderSession.readingAvailable,
      isAnalyticsEnabled: isAnalyticsEnabledUseCase(),
      biometricState: getBiometricStateUseCase(),
      isActivityHistoryEnabled: getActivityHistoryEnabledSubjectUseCase().value)
  }

  // MARK: Private

  @Injected(\.deviceInfoProvider) private var deviceInfoProvider: DeviceInfoProviderProtocol
  @Injected(\.getAppVersionUseCase) private var getAppVersionUseCase: GetAppVersionUseCaseProtocol
  @Injected(\.getBuildNumberUseCase) private var getBuildNumberUseCase: GetBuildNumberUseCaseProtocol
  @Injected(\.getBiometricStateUseCase) private var getBiometricStateUseCase: GetBiometricStateUseCaseProtocol
  @Injected(\.isAnalyticsEnabledUseCase) private var isAnalyticsEnabledUseCase: IsAnalyticsEnabledUseCaseProtocol
  @Injected(\.getActivityHistoryEnabledSubjectUseCase) private var getActivityHistoryEnabledSubjectUseCase: GetActivityHistoryEnabledSubjectUseCaseProtocol
}
