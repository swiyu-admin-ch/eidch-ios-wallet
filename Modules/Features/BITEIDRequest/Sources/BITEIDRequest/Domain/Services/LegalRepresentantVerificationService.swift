import BITCore
import BITQRCode
import FactoryKit
import Foundation
import Spyable

// MARK: - LegalRepresentantVerificationServiceProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol LegalRepresentantVerificationServiceProtocol: Sendable {
  func getURL(for caseId: String) async throws -> URL
  func getQRCode(for caseId: String) async throws -> (imageData: Data, shareLink: URL)
}

// MARK: - LegalRepresentantVerificationService

struct LegalRepresentantVerificationService: LegalRepresentantVerificationServiceProtocol {

  // MARK: Internal

  func getURL(for caseId: String) async throws -> URL {
    let verification = try await sidRepository.fetchLegalRepresentantVerification(for: caseId)
    return verification.requestUrl
  }

  func getQRCode(for caseId: String) async throws -> (imageData: Data, shareLink: URL) {
    let verification = try await sidRepository.fetchLegalRepresentantVerification(for: caseId)

    guard let qrCodeData = qrCodeGenerator.generate(from: verification.requestUrl.absoluteString) else {
      throw LegalRepresentantVerificationServiceError.failedToGenerateQRCode
    }

    return (qrCodeData, verification.verifierLink)
  }

  // MARK: Private

  @Injected(\.qrCodeGenerator) private var qrCodeGenerator: QRCodeGeneratorProtocol
  @Injected(\.sidRepository) private var sidRepository: SIDRepositoryProtocol
}

// MARK: - LegalRepresentantVerificationServiceError

enum LegalRepresentantVerificationServiceError: String, AppError {
  case failedToGenerateQRCode = "LR000"

  var failureReason: String? {
    switch self {
    case .failedToGenerateQRCode: "Failed to generate QR code for legal representant verification"
    }
  }
}
