import BITAVWrapper
import BITCore
import BITEIDRequestShared
import Foundation
import Spyable

// MARK: - AVBeamNFCServiceProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol AVBeamNFCServiceProtocol {
  func fetchResult(for caseId: String, packageResult: AVBeamPackageResult) throws -> NFCScanResult
}

// MARK: - AVBeamNFCService

struct AVBeamNFCService: AVBeamNFCServiceProtocol {

  // MARK: Internal

  func fetchResult(for caseId: String, packageResult: AVBeamPackageResult) throws -> NFCScanResult {
    let nfcScanResult = try getNFCScanResult(from: packageResult.files)

    guard
      let summary = nfcScanResult.steps.first?.summary,
      let nfc = nfcScanResult.steps.first?.nfc,
      let faceImagePath = nfc.images.first?.faceImagePath
    else {
      throw AVBeamNFCServiceError.invalidExtractedData
    }

    guard let faceImageFile = getFaceImage(from: packageResult.files, path: faceImagePath) else {
      throw AVBeamNFCServiceError.cannotReadPicture
    }

    return NFCScanResult(
      facePicture: faceImageFile.data,
      surname: summary.lastName,
      givenName: summary.firstName,
      passportNumber: summary.documentNumber,
      expirationDate: summary.dateOfExpiry)
  }

  // MARK: Private

  private func getNFCScanResult(from files: [AVBeamFile]) throws -> ScanExtractedData {
    guard
      let nfcFile = files.first(where: { file in file.type == .json && file.description == EIDRequestCaseFile.resultJsonFileName })
    else {
      throw AVBeamNFCServiceError.cannotFindResultFile
    }

    return try JSONDecoder().decode(ScanExtractedData.self, from: nfcFile.data)
  }

  private func getFaceImage(from files: [AVBeamFile], path: String) -> AVBeamFile? {
    files.first(where: { file in file.type == .jpg && file.description == path })
  }
}

// MARK: - AVBeamNFCServiceError

enum AVBeamNFCServiceError: String, AppError {
  case invalidExtractedData = "NF400"
  case cannotReadPicture = "NF401"
  case cannotFindResultFile = "NF402"

  var failureReason: String? {
    switch self {
    case .invalidExtractedData: "Extracted NFC data is missing some information"
    case .cannotReadPicture: "Cannot read picture from NFC"
    case .cannotFindResultFile: "Cannot find NFC scan result file"
    }
  }
}
