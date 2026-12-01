import FactoryKit
import Testing
import XCTest
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITTestingCore

struct CompareScanDocumentOutputUseCaseTests {

  // MARK: Lifecycle

  init() {
    resultJsonFile = EIDRequestCaseFile(fileName: EIDRequestCaseFile.resultJsonFileName, mime: .json, data: ScanExtractedData.mockData(documentNumber: documentNumber), category: .documentScan)
    mockScanDocumentOutput = ScanDocumentOutput(mrz: .Mock.sample, files: [resultJsonFile], identityType: .passport)

    let eIDRequestCaseRepository = EIDRequestCaseRepositoryProtocolSpy()
    eIDRequestCaseRepository.getFileForRequestCaseIdNameCategoryReturnValue = resultJsonFile
    self.eIDRequestCaseRepository = eIDRequestCaseRepository

    Container.shared.eIDRequestCaseRepository.register { eIDRequestCaseRepository }

    useCase = CompareScanDocumentOutputUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsTrue() async {
    let result = await useCase(for: mockCaseId, with: mockScanDocumentOutput)

    #expect(result == true)
    #expect(eIDRequestCaseRepository.getFileForRequestCaseIdNameCategoryCallsCount == 1)
    #expect(eIDRequestCaseRepository.getFileForRequestCaseIdNameCategoryReceivedArguments?.id == mockCaseId)
    #expect(eIDRequestCaseRepository.getFileForRequestCaseIdNameCategoryReceivedArguments?.category == .documentScan)
    #expect(eIDRequestCaseRepository.getFileForRequestCaseIdNameCategoryReceivedArguments?.name == EIDRequestCaseFile.resultJsonFileName)
  }

  @Test
  func callAsFunction_getRequestCaseFileFails_returnsFalse() async {
    eIDRequestCaseRepository.getFileForRequestCaseIdNameCategoryThrowableError = TestingError.error

    let result = await useCase(for: mockCaseId, with: mockScanDocumentOutput)

    #expect(result == false)
  }

  @Test
  func callAsFunction_getRequestCaseFilesReturnsDocumentWithWrongData_returnsFalse() async {
    eIDRequestCaseRepository.getFileForRequestCaseIdNameCategoryReturnValue = EIDRequestCaseFile(
      fileName: EIDRequestCaseFile.resultJsonFileName,
      mime: .json,
      data: ScanExtractedData.mockData(documentNumber: wrongDocumentNumber),
      category: .documentScan)

    let result = await useCase(for: mockCaseId, with: mockScanDocumentOutput)

    #expect(result == false)
  }

  // MARK: Private

  private let documentNumber = "123456789"
  private let wrongDocumentNumber = "987654321"

  private let resultJsonFile: EIDRequestCaseFile
  private var useCase: CompareScanDocumentOutputUseCase
  private let mockCaseId = "caseId"
  private var mockScanDocumentOutput: ScanDocumentOutput
  private var eIDRequestCaseRepository: EIDRequestCaseRepositoryProtocolSpy
}
