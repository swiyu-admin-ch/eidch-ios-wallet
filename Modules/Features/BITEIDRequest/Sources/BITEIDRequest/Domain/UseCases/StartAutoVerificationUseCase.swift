import CoreNFC
import FactoryKit
import Spyable

// MARK: - StartAutoVerificationUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol StartAutoVerificationUseCaseProtocol: Sendable {
  func execute(for caseId: String) async throws -> AutoVerificationResponse
}

// MARK: - StartAutoVerificationUseCase

struct StartAutoVerificationUseCase: StartAutoVerificationUseCaseProtocol {

  // MARK: Internal

  func execute(for caseId: String) async throws -> AutoVerificationResponse {
    try await sidRepository.startAutoVerification(caseId: caseId, autoVerificationType: .av1, isNFCAvailable: NFCTagReaderSession.readingAvailable)
  }

  // MARK: Private

  @Injected(\.sidRepository) private var sidRepository: SIDRepositoryProtocol
}
