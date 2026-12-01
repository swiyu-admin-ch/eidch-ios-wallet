import BITAVWrapper
import BITEIDRequestShared
import FactoryKit
import Foundation
import Spyable


@Spyable(behindPreprocessorFlag: "DEBUG")
protocol SaveEIDRequestFilesUseCaseProtocol: Sendable {
  func execute(_ files: [EIDRequestCaseFile], forRequestCaseId caseId: String) async throws
}


struct SaveEIDRequestFilesUseCase: SaveEIDRequestFilesUseCaseProtocol {

  // MARK: Public

  func execute(_ files: [EIDRequestCaseFile], forRequestCaseId caseId: String) async throws {
    try await repository.save(files: files, forRequestCaseId: caseId)
  }

  // MARK: Private

  @Injected(\.eIDRequestCaseRepository) private var repository

}
