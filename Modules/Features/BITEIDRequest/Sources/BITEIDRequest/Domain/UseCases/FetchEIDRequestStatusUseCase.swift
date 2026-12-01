import BITEIDRequestShared
import FactoryKit
import Foundation
import Spyable


@Spyable(behindPreprocessorFlag: "DEBUG")
protocol FetchEIDRequestStatusUseCaseProtocol: Sendable {
  func execute(for caseId: String) async throws -> EIDRequestStatus
}


struct FetchEIDRequestStatusUseCase: FetchEIDRequestStatusUseCaseProtocol {
  func execute(for caseId: String) async throws -> EIDRequestStatus {
    try await sidRepository.fetchRequestStatus(for: caseId)
  }

  @Injected(\.sidRepository) private var sidRepository
}
