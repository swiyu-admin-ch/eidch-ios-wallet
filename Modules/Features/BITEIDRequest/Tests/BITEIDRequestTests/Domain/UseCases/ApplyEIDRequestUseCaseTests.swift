import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITTestingCore

@Suite(.container)
struct ApplyEIDRequestUseCaseTests {

  // MARK: Lifecycle

  init() throws {
    let sidRepository = SIDRepositoryProtocolSpy()
    sidRepository.applyWithReturnValue = mockEIDRequestResponse
    sidRepository.fetchRequestStatusForReturnValue = mockEIDRequestStatus
    self.sidRepository = sidRepository

    let eIDRequestCaseRepository = EIDRequestCaseRepositoryProtocolSpy()
    eIDRequestCaseRepository.createEIDRequestCaseReturnValue = mockSavedRequestCase
    eIDRequestCaseRepository.updateReturnValue = mockUpdatedRequestCase
    self.eIDRequestCaseRepository = eIDRequestCaseRepository

    Container.shared.sidRepository.register { sidRepository }
    Container.shared.eIDRequestCaseRepository.register { eIDRequestCaseRepository }

    scanDocumentOutput = try ScanDocumentOutput(
      mrz: MRZ(values: MRZ.Mock.sampleValues),
      files: EIDRequestCaseFile.Mock.sampleArray,
      identityType: .identityCard)
    useCase = ApplyEIDRequestUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsUpdatedRequestCase() async throws {
    let result = try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)

    #expect(result == mockUpdatedRequestCase)
  }

  @Test
  func callAsFunction_success_appliesWithPayload() async throws {
    _ = try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)

    #expect(sidRepository.applyWithCallsCount == 1)
    #expect(sidRepository.applyWithReceivedBody == mockPayload)
  }

  @Test
  func callAsFunction_withLegalRepresentant_forwardsFlagInPayload() async throws {
    _ = try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: true)

    #expect(sidRepository.applyWithReceivedBody?.hasLegalRepresentant == true)
  }

  @Test
  func callAsFunction_success_createsRequestCaseFromResponseWithoutState() async throws {
    _ = try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)

    let createdRequestCase = try #require(eIDRequestCaseRepository.createEIDRequestCaseReceivedEIDRequestCase)
    #expect(eIDRequestCaseRepository.createEIDRequestCaseCallsCount == 1)
    #expect(createdRequestCase.id == mockEIDRequestResponse.caseId)
    #expect(createdRequestCase.rawMRZ == MRZ.Mock.sampleValues.joined(separator: ";"))
    #expect(createdRequestCase.documentNumber == mockEIDRequestResponse.identityNumber)
    #expect(createdRequestCase.firstName == mockEIDRequestResponse.firstName)
    #expect(createdRequestCase.lastName == mockEIDRequestResponse.lastName)
    #expect(createdRequestCase.selectedDocumentType == scanDocumentOutput.identityType)
    #expect(createdRequestCase.state == nil)
  }

  @Test
  func callAsFunction_success_savesFilesForSavedRequestCase() async throws {
    _ = try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)

    #expect(eIDRequestCaseRepository.saveFilesForRequestCaseIdCallsCount == 1)
    #expect(eIDRequestCaseRepository.saveFilesForRequestCaseIdReceivedArguments?.id == mockSavedRequestCase.id)
    #expect(eIDRequestCaseRepository.saveFilesForRequestCaseIdReceivedArguments?.files == scanDocumentOutput.files)
  }

  @Test
  func callAsFunction_success_updatesSavedRequestCaseWithFetchedState() async throws {
    _ = try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)

    let updatedRequestCase = try #require(eIDRequestCaseRepository.updateReceivedEIDRequestCase)
    #expect(sidRepository.fetchRequestStatusForCallsCount == 1)
    #expect(sidRepository.fetchRequestStatusForReceivedCaseId == mockSavedRequestCase.id)
    #expect(eIDRequestCaseRepository.updateCallsCount == 1)
    #expect(updatedRequestCase.id == mockSavedRequestCase.id)
    #expect(updatedRequestCase.state?.state == mockEIDRequestStatus.state)
    #expect(updatedRequestCase.state?.onlineSessionStartOpenAt == mockEIDRequestStatus.queueInformation?.onlineSessionStartOpenAt)
  }

  @Test
  func callAsFunction_applyFails_rethrowsError() async {
    sidRepository.applyWithThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)
    }
    #expect(!eIDRequestCaseRepository.createEIDRequestCaseCalled)
    #expect(!sidRepository.fetchRequestStatusForCalled)
  }

  @Test
  func callAsFunction_applyFailsWithNoEMRTD_throwsDocumentHasNoChip() async {
    sidRepository.applyWithThrowableError = SIDRepositoryError.noChipDocument

    await #expect(throws: ApplyEIDRequestUseCaseError.documentHasNoChip) {
      try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)
    }
    #expect(!eIDRequestCaseRepository.createEIDRequestCaseCalled)
    #expect(!eIDRequestCaseRepository.saveFilesForRequestCaseIdCalled)
    #expect(!sidRepository.fetchRequestStatusForCalled)
  }

  @Test
  func callAsFunction_applyFailsWithOtherSIDError_rethrowsError() async {
    sidRepository.applyWithThrowableError = SIDRepositoryError.invalidClientAttestation

    await #expect(throws: SIDRepositoryError.invalidClientAttestation) {
      try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)
    }
  }

  @Test
  func callAsFunction_createRequestCaseFails_rethrowsError() async {
    eIDRequestCaseRepository.createEIDRequestCaseThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)
    }
    #expect(!eIDRequestCaseRepository.saveFilesForRequestCaseIdCalled)
    #expect(!sidRepository.fetchRequestStatusForCalled)
  }

  @Test
  func callAsFunction_saveFilesFails_rethrowsError() async {
    eIDRequestCaseRepository.saveFilesForRequestCaseIdThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)
    }
    #expect(eIDRequestCaseRepository.createEIDRequestCaseCalled)
    #expect(!sidRepository.fetchRequestStatusForCalled)
  }

  @Test
  func callAsFunction_fetchRequestStatusFails_returnsSavedRequestCase() async throws {
    sidRepository.fetchRequestStatusForThrowableError = TestingError.error

    let result = try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)

    #expect(result == mockSavedRequestCase)
    #expect(eIDRequestCaseRepository.createEIDRequestCaseCallsCount == 1)
    #expect(eIDRequestCaseRepository.saveFilesForRequestCaseIdCallsCount == 1)
    #expect(!eIDRequestCaseRepository.updateCalled)
  }

  @Test
  func callAsFunction_updateFails_rethrowsError() async {
    eIDRequestCaseRepository.updateThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(scanDocumentOutput: scanDocumentOutput, hasLegalRepresentant: false)
    }
  }

  // MARK: Private

  private let useCase: ApplyEIDRequestUseCase
  private let scanDocumentOutput: ScanDocumentOutput
  private let sidRepository: SIDRepositoryProtocolSpy
  private let eIDRequestCaseRepository: EIDRequestCaseRepositoryProtocolSpy

  private let mockPayload = MRZData.Mock.array.first?.payload
  private let mockEIDRequestResponse: EIDRequestResponse = .Mock.sample
  private let mockEIDRequestStatus: EIDRequestStatus = .Mock.inQueueSample
  private let mockSavedRequestCase: EIDRequestCase = .Mock.sampleWithoutState
  private let mockUpdatedRequestCase: EIDRequestCase = .Mock.sampleInQueue

}
