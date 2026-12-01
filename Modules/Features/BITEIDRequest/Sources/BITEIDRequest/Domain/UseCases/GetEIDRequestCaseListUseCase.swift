import BITCore
import BITEIDRequestShared
import FactoryKit
import Foundation
import Spyable


@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol GetEIDRequestCaseListUseCaseProtocol: Sendable {
  func callAsFunction() async throws -> [EIDRequestCase]
}


struct GetEIDRequestCaseListUseCase: GetEIDRequestCaseListUseCaseProtocol {

  // MARK: Internal

  func callAsFunction() async throws -> [EIDRequestCase] {
    try await eIDRequestCaseRepository.getAll()
      .reorder(by: requestCasePriorityOrder, using: { $0.state?.state }, thenCompare: { $0.createdAt < $1.createdAt })
  }

  // MARK: Private

  @Injected(\.requestCasePriorityOrder) private var requestCasePriorityOrder: [EIDRequestStatus.State]
  @Injected(\.eIDRequestCaseRepository) private var eIDRequestCaseRepository: EIDRequestCaseRepositoryProtocol
}
