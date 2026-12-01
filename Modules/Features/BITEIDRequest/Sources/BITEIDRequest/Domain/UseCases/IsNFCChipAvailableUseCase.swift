import BITCore
import BITEIDRequestShared
import Foundation
import Spyable

// MARK: - IsNFCChipAvailableUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol IsNFCChipAvailableUseCaseProtocol: Sendable {
  func callAsFunction(for documentOutput: ScanDocumentOutput) throws -> Bool
}

// MARK: - IsNFCChipAvailableUseCase

struct IsNFCChipAvailableUseCase: IsNFCChipAvailableUseCaseProtocol {
  func callAsFunction(for documentOutput: ScanDocumentOutput) throws -> Bool {
    guard
      let resultFile = documentOutput.files.first(where: { file in
        file.fileName == EIDRequestCaseFile.resultJsonFileName && file.category == .documentScan
      })
    else {
      throw IsNFCChipAvailableUseCaseError.cannotFindResultFile
    }

    let result = try JSONDecoder().decode(ScanExtractedData.self, from: resultFile.data)

    guard let nfcState = result.steps.first?.nfcPrediction?.nfcState else {
      throw IsNFCChipAvailableUseCaseError.cannotFindNFCResult
    }

    return switch nfcState {
    case .noData,
         .present,
         .unsure: true
    case .absent: false
    }
  }
}

// MARK: - IsNFCChipAvailableUseCaseError

enum IsNFCChipAvailableUseCaseError: String, AppError {
  case cannotFindResultFile
  case cannotFindNFCResult

  var failureReason: String? {
    switch self {
    case .cannotFindResultFile: "Cannot find the result file from document scan"
    case .cannotFindNFCResult: "Cannot find the NFC result"
    }
  }
}
