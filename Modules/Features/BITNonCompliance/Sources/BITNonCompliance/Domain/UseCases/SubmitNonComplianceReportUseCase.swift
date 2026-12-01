import FactoryKit
import Foundation
import Spyable

// MARK: - SubmitNonComplianceReportUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol SubmitNonComplianceReportUseCaseProtocol: Sendable {
  func callAsFunction(
    type: NonComplianceReportType,
    description: String,
    context: String,
    email: String,
    subject: NonComplianceReportSubject) async throws
}

// MARK: - SubmitNonComplianceReportUseCase

struct SubmitNonComplianceReportUseCase: SubmitNonComplianceReportUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(
    type: NonComplianceReportType,
    description: String,
    context: String,
    email: String,
    subject: NonComplianceReportSubject) async throws
  {
    let report = NonComplianceReport(
      type: type,
      description: description,
      context: context,
      email: email,
      evidence: subject.evidence)

    try await nonComplianceRepository.create(report)
  }

  // MARK: Private

  @Injected(\.nonComplianceRepository) private var nonComplianceRepository: NonComplianceRepositoryProtocol
}
