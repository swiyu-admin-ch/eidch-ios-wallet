import BITActivity
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITNonCompliance
@testable import BITTestingCore

@Suite(.container)
struct SubmitNonComplianceReportUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = repository
    Container.shared.nonComplianceRepository.register { repository }
    useCase = SubmitNonComplianceReportUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_presentationActivity_submitsTheEvidenceTheSubjectCarries() async throws {
    try await useCase(
      type: .excessiveDataRequest,
      description: descriptionMock,
      context: contextMock,
      email: emailMock,
      subject: subjectMock)

    #expect(repository.createCallsCount == 1)

    let report = try #require(repository.createReceivedReport)
    #expect(report.type == .excessiveDataRequest)
    #expect(report.description == descriptionMock)
    #expect(report.context == contextMock)
    #expect(report.email == emailMock)
    #expect(report.evidence == .verifier(.Mock.default))
  }

  @Test
  func callAsFunction_reportWithBlankOptionalText_carriesItThrough() async throws {
    try await useCase(type: .other, description: "", context: "", email: "", subject: subjectMock)

    let report = try #require(repository.createReceivedReport)
    #expect(report.description == "")
    #expect(report.context == "")
    #expect(report.email == "")
  }

  @Test
  func callAsFunction_submissionFails_propagatesTheError() async throws {
    repository.createThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(type: .excessiveDataRequest, description: descriptionMock, context: "", email: "", subject: subjectMock)
    }
  }

  // MARK: Private

  private let useCase: SubmitNonComplianceReportUseCase
  private let emailMock = "admin@example.com"
  private let contextMock = "https://some-verifier.ch"
  private let descriptionMock = String(repeating: "x", count: 20)
  private let repository = NonComplianceRepositoryProtocolSpy()

  private var subjectMock: NonComplianceReportSubject {
    NonComplianceReportSubject(
      evidence: .verifier(.Mock.default),
      actorDisplay: NonComplianceActorDisplay(name: "Alpenblick Getränke AG", image: nil))
  }
}
