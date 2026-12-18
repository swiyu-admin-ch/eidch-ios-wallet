import BITAppAuth

// MARK: - TechnicalInfo

struct TechnicalInfo: Equatable {
  let appVersion: String
  let buildNumber: String
  let deviceModel: String
  let osVersion: String
  let isSecureEnclaveAvailable: Bool
  let isNFCAvailable: Bool
  let isAnalyticsEnabled: Bool
  let biometricState: BiometricState
  let isActivityHistoryEnabled: Bool
}
