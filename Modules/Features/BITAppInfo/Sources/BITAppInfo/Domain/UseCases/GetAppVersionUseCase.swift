import FactoryKit
import Foundation
import Spyable

// MARK: - GetAppVersionUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetAppVersionUseCaseProtocol: Sendable {
  func callAsFunction() throws -> Version
}

// MARK: - GetAppVersionUseCase

struct GetAppVersionUseCase: GetAppVersionUseCaseProtocol {

  func callAsFunction() throws -> Version {
    try repository.getVersion()
  }

  @Injected(\.appVersionRepository) private var repository: AppVersionRepositoryProtocol

}
