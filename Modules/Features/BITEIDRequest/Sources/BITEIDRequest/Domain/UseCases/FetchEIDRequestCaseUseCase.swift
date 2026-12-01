import BITEIDRequestShared
import FactoryKit
import Foundation
import Spyable


@Spyable(behindPreprocessorFlag: "DEBUG")
protocol FetchEIDRequestCaseUseCaseProtocol: Sendable {
  func execute(caseId: String) async throws -> EIDRequestCase
}


struct FetchEIDRequestCaseUseCase: FetchEIDRequestCaseUseCaseProtocol {
  func execute(caseId: String) async throws -> EIDRequestCase {
    try await repository.get(id: caseId)
  }

  @Injected(\.eIDRequestCaseRepository) private var repository
}
