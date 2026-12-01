import BITCore
import Foundation
import Spyable

// MARK: - AppIdentifierRepositoryProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AppIdentifierRepositoryProtocol: Sendable {
  func get() throws -> String
}

// MARK: - AppIdentifierRepository

struct AppIdentifierRepository: AppIdentifierRepositoryProtocol {
  func get() throws -> String {
    guard let identifier = Bundle.main.infoDictionary?[Self.appIdentifierKey] as? String else {
      throw AppIdentifierRepositoryError.notFound
    }

    return identifier
  }

  private static let appIdentifierKey = "CFBundleIdentifier"
}

// MARK: - AppIdentifierRepositoryError

enum AppIdentifierRepositoryError: String, AppError {
  case notFound = "AI000"

  var failureReason: String? {
    switch self {
    case .notFound: "App identifier not found in CFBundle"
    }
  }
}
