import FactoryKit
import Foundation
import Spyable

// MARK: - GetBuildNumberUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetBuildNumberUseCaseProtocol {
  func callAsFunction() throws -> BuildNumber
}

// MARK: - GetBuildNumberUseCase

struct GetBuildNumberUseCase: GetBuildNumberUseCaseProtocol {

  func callAsFunction() throws -> BuildNumber {
    try BuildNumber(repository.getBuildNumber())
  }

  @Injected(\.appVersionRepository) private var repository: AppVersionRepositoryProtocol

}
