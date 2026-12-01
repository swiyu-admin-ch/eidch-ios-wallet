import FactoryKit
import Foundation
import Spyable


@Spyable(behindPreprocessorFlag: "DEBUG")
protocol DeleteEIDRequestCaseFileUseCaseProtocol: Sendable {
  func execute(forRequestCaseId id: String) async throws
}


struct DeleteEIDRequestCaseFileUseCase: DeleteEIDRequestCaseFileUseCaseProtocol {

  // MARK: Internal

  func execute(forRequestCaseId id: String) async throws {
    try await repository.deleteAllFiles(forRequestCaseId: id)
  }

  // MARK: Private

  @Injected(\.eIDRequestCaseRepository) private var repository: EIDRequestCaseRepositoryProtocol
}
