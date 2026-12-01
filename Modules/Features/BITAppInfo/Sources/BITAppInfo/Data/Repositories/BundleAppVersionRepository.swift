import BITCore
import Foundation
import Spyable

// MARK: - AppVersionRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AppVersionRepositoryProtocol: Sendable {
  func getVersion() throws -> Version
  func getBuildNumber() throws -> Int
}

// MARK: - BundleAppVersionRepository

struct BundleAppVersionRepository: AppVersionRepositoryProtocol {
  private let appVersionKey = "CFBundleShortVersionString"
  private let buildNumberKey = "CFBundleVersion"

  func getVersion() throws -> Version {
    guard let version = Bundle.main.infoDictionary?[appVersionKey] as? String else { throw AppVersionError.versionNotFound }
    return Version(version)
  }

  func getBuildNumber() throws -> Int {
    guard let buildNumber = Bundle.main.infoDictionary?[buildNumberKey] as? String else { throw AppVersionError.buildNumberNotFound }
    return Int(buildNumber) ?? -1
  }

}

// MARK: - AppVersionError

enum AppVersionError: String, AppError {
  case versionNotFound = "AV000"
  case buildNumberNotFound = "AV001"

  var failureReason: String? {
    switch self {
    case .versionNotFound: "Version not found in CFBundle"
    case .buildNumberNotFound: "Build number not found in CFBundle"
    }
  }
}
