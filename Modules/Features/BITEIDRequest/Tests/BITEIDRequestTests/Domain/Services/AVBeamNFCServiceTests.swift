import Foundation
import Testing
@testable import BITAVWrapper
@testable import BITEIDRequest
@testable import BITEIDRequestShared

struct AVBeamNFCServiceTests {

  // MARK: Internal

  @Test
  func fetchResult_success() throws {
    let packageResult = AVBeamPackageResult.Mock.with(files: [mockFaceImageFile, resultJsonFile])

    let result = try service.fetchResult(for: mockCaseId, packageResult: packageResult)

    #expect(result.facePicture == mockFaceImageFile.data)

    let summary = try #require(mockScanResult.steps.first?.summary)
    #expect(result.surname == summary.lastName)
    #expect(result.givenName == summary.firstName)
    #expect(result.passportNumber == summary.documentNumber)
    #expect(result.expirationDate == summary.dateOfExpiry)
  }

  @Test
  func fetchResult_withNoPicture_throwsError() throws {
    let mockAvBeamPackageResultWithoutPicture = AVBeamPackageResult.Mock.with(files: [resultJsonFile])

    #expect(throws: AVBeamNFCServiceError.cannotReadPicture) {
      _ = try service.fetchResult(for: mockCaseId, packageResult: mockAvBeamPackageResultWithoutPicture)
    }
  }

  @Test
  func fetchResult_withNoResultFile_throwsError() throws {
    let mockAvBeamPackageResultWithoutResultFile = AVBeamPackageResult.Mock.with(files: [])

    #expect(throws: AVBeamNFCServiceError.cannotFindResultFile) {
      _ = try service.fetchResult(for: mockCaseId, packageResult: mockAvBeamPackageResultWithoutResultFile)
    }
  }

  @Test
  func fetchResult_withIncompleteResultData_throwsError() throws {
    let incompleteResultJsonFile = AVBeamFile(type: .json, description: EIDRequestCaseFile.resultJsonFileName, data: ScanExtractedData.incompleteSampleData)
    let mockAvBeamPackageResult = AVBeamPackageResult.Mock.with(files: [mockFaceImageFile, incompleteResultJsonFile])

    #expect(throws: AVBeamNFCServiceError.invalidExtractedData) {
      _ = try service.fetchResult(for: mockCaseId, packageResult: mockAvBeamPackageResult)
    }
  }

  // MARK: Private

  private let mockCaseId = "mockCaseId"

  private let mockScanResult = ScanExtractedData.sample
  private let resultJsonFile = AVBeamFile(type: .json, description: EIDRequestCaseFile.resultJsonFileName, data: ScanExtractedData.sampleData)
  private let mockFaceImageFile = AVBeamFile(type: .jpg, description: "image_path", data: Data())

  private let service = AVBeamNFCService()

}
