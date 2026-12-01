import Foundation
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared

struct IsNFCChipAvailableUseCaseTests {

  // MARK: Internal

  @Test(arguments: [
    ScanExtractedData.Step.NFCPrediction.NFCState.present,
    .unsure,
    .noData,
  ])
  func callAsFunction_chipNotAbsent_returnsTrue(nfcState: ScanExtractedData.Step.NFCPrediction.NFCState) throws {
    let output = makeOutput(files: [makeResultFile(nfcState: nfcState)])

    #expect(try useCase(for: output))
  }

  @Test
  func callAsFunction_chipAbsent_returnsFalse() throws {
    let output = makeOutput(files: [makeResultFile(nfcState: .absent)])

    #expect(try !useCase(for: output))
  }

  @Test
  func callAsFunction_withoutFiles_throwsCannotFindResultFile() {
    let output = makeOutput(files: [])

    #expect(throws: IsNFCChipAvailableUseCaseError.cannotFindResultFile) {
      try useCase(for: output)
    }
  }

  @Test
  func callAsFunction_resultFileWithOtherCategory_throwsCannotFindResultFile() {
    let output = makeOutput(files: [makeResultFile(nfcState: .present, category: .nfcScan)])

    #expect(throws: IsNFCChipAvailableUseCaseError.cannotFindResultFile) {
      try useCase(for: output)
    }
  }

  @Test
  func callAsFunction_otherDocumentScanFile_throwsCannotFindResultFile() {
    let otherFile = EIDRequestCaseFile(
      fileName: "other.json",
      mime: .json,
      data: ScanExtractedData.mockData(documentNumber: documentNumber, nfcPrediction: ScanExtractedData.Step.NFCPrediction(nfcState: .present)),
      category: .documentScan)
    let output = makeOutput(files: [otherFile])

    #expect(throws: IsNFCChipAvailableUseCaseError.cannotFindResultFile) {
      try useCase(for: output)
    }
  }

  @Test
  func callAsFunction_withoutNFCPrediction_throwsCannotFindNFCResult() {
    let resultFile = EIDRequestCaseFile(
      fileName: EIDRequestCaseFile.resultJsonFileName,
      mime: .json,
      data: ScanExtractedData.mockData(documentNumber: documentNumber),
      category: .documentScan)
    let output = makeOutput(files: [resultFile])

    #expect(throws: IsNFCChipAvailableUseCaseError.cannotFindNFCResult) {
      try useCase(for: output)
    }
  }

  @Test
  func callAsFunction_invalidResultFile_throwsDecodingError() {
    let resultFile = EIDRequestCaseFile(
      fileName: EIDRequestCaseFile.resultJsonFileName,
      mime: .json,
      data: Data("invalid".utf8),
      category: .documentScan)
    let output = makeOutput(files: [resultFile])

    #expect(throws: DecodingError.self) {
      try useCase(for: output)
    }
  }

  // MARK: Private

  private let useCase = IsNFCChipAvailableUseCase()
  private let documentNumber = "123456789"

  private func makeResultFile(
    nfcState: ScanExtractedData.Step.NFCPrediction.NFCState,
    category: EIDRequestCaseFile.Category = .documentScan)
    -> EIDRequestCaseFile
  {
    EIDRequestCaseFile(
      fileName: EIDRequestCaseFile.resultJsonFileName,
      mime: .json,
      data: ScanExtractedData.mockData(documentNumber: documentNumber, nfcPrediction: ScanExtractedData.Step.NFCPrediction(nfcState: nfcState)),
      category: category)
  }

  private func makeOutput(files: [EIDRequestCaseFile]) -> ScanDocumentOutput {
    ScanDocumentOutput(mrz: .Mock.sample, files: files, identityType: .identityCard)
  }

}
