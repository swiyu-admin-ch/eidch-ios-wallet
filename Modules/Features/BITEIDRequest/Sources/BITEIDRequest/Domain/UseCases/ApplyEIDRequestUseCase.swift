import BITCore
import BITEIDRequestShared
import FactoryKit
import Foundation
import Spyable


@Spyable(behindPreprocessorFlag: "DEBUG")
protocol ApplyEIDRequestUseCaseProtocol: Sendable {
  func callAsFunction(scanDocumentOutput: ScanDocumentOutput, hasLegalRepresentant: Bool) async throws -> EIDRequestCase
}


public struct ApplyEIDRequestUseCase: ApplyEIDRequestUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(scanDocumentOutput: ScanDocumentOutput, hasLegalRepresentant: Bool) async throws -> EIDRequestCase {
    let payload = EIDRequestPayload(mrz: scanDocumentOutput.mrz.values, hasLegalRepresentant: hasLegalRepresentant)
    let response = try await apply(payload)

    let requestCase = EIDRequestCase(
      id: response.caseId,
      rawMRZ: payload.mrz,
      documentNumber: response.identityNumber,
      selectedDocumentType: scanDocumentOutput.identityType,
      lastName: response.lastName,
      firstName: response.firstName)

    let savedRequestCase = try await saveRequestCase(requestCase, files: scanDocumentOutput.files)
    return try await refreshStatus(of: savedRequestCase)
  }

  // MARK: Private

  @Injected(\.sidRepository) private var sidRepository: SIDRepositoryProtocol
  @Injected(\.eIDRequestCaseRepository) private var eIDRequestCaseRepository: EIDRequestCaseRepositoryProtocol

  private func apply(_ payload: EIDRequestPayload) async throws -> EIDRequestResponse {
    do {
      return try await sidRepository.apply(with: payload)
    } catch SIDRepositoryError.noChipDocument {
      throw ApplyEIDRequestUseCaseError.documentHasNoChip
    }
  }

  private func saveRequestCase(_ requestCase: EIDRequestCase, files: [EIDRequestCaseFile]) async throws -> EIDRequestCase {
    let savedRequestCase = try await eIDRequestCaseRepository.create(eIDRequestCase: requestCase)
    try await eIDRequestCaseRepository.save(files: files, forRequestCaseId: savedRequestCase.id)
    return savedRequestCase
  }

  private func refreshStatus(of requestCase: EIDRequestCase) async throws -> EIDRequestCase {
    guard let status = try? await sidRepository.fetchRequestStatus(for: requestCase.id) else {
      return requestCase // persisted, state nil; next refresh fills it
    }

    var copyRequestCase = requestCase
    copyRequestCase.state = EIDRequestState(status: status)

    return try await eIDRequestCaseRepository.update(copyRequestCase)
  }
}


enum ApplyEIDRequestUseCaseError: String, AppError {
  case documentHasNoChip

  var failureReason: String? {
    switch self {
    case .documentHasNoChip: "Document does not have a NFC chip"
    }
  }
}
