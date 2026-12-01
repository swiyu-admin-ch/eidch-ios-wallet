import BITActivity
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITNonCompliance
@testable import BITTestingCore
@testable import BITTheming

// MARK: - NonComplianceFormViewModelTests

@MainActor
@Suite(.container)
struct NonComplianceFormViewModelTests {

  // MARK: Lifecycle

  init() {
    let validator = validator
    let submitUseCase = submitUseCase
    validator.validateForReturnValue = .valid

    Container.shared.nonComplianceFormValidator.register { validator }
    Container.shared.submitNonComplianceReportUseCase.register { submitUseCase }

    viewModel = NonComplianceFormViewModel(reportType: .excessiveDataRequest, subject: Self.subject(actor: Self.actorDisplayMock))
  }

  // MARK: Internal

  @Test
  func init_showsTheReportedActorAndEmptyFields() throws {
    let result = try #require(resultState(of: viewModel))
    #expect(result.actorName == Self.actorDisplayMock.name)
    #expect(result.actorImage == Self.actorDisplayMock.image)
    #expect(viewModel.description == "")
    #expect(viewModel.reference == "")
    #expect(viewModel.email == "")
  }

  @Test
  func init_validatesTheEmptyMandatoryFieldsUpfront() throws {
    validator.validateForReturnValue = .tooShort

    let viewModel = NonComplianceFormViewModel(reportType: .excessiveDataRequest, subject: Self.subject(actor: Self.actorDisplayMock))

    let result = try #require(resultState(of: viewModel))
    #expect(result.validations[.description] == .tooShort)
    #expect(result.isSendingEnabled == false)
    #expect(validator.validateForReceivedInvocations.contains { $0.field == .description && $0.value.isEmpty })
    #expect(validator.validateForReceivedInvocations.contains { $0.field == .email && $0.value.isEmpty })
  }

  @Test
  func init_subjectWithoutAnActorDisplay_showsNoActor() throws {
    let viewModel = NonComplianceFormViewModel(reportType: .excessiveDataRequest, subject: Self.subject(actor: nil))

    let result = try #require(resultState(of: viewModel))
    #expect(result.actorName == nil)
    #expect(result.actorImage == nil)
  }

  @Test
  func sensitiveDataWarning_reportTypeTransmittingTheCredential_warnsTheReporter() {
    let viewModel = NonComplianceFormViewModel(reportType: .illegalContentOrPurpose, subject: Self.subject(actor: Self.actorDisplayMock))
    #expect(viewModel.sensitiveDataWarning != nil)
  }

  @Test
  func sensitiveDataWarning_reportTypeWithholdingTheCredential_showsNoWarning() {
    #expect(viewModel.sensitiveDataWarning == nil)
  }

  @Test(arguments: [NonComplianceFormField.description, .reference, .email])
  func setFieldValue_storesTheValidationTheValidatorReturns(field: NonComplianceFormField) async throws {
    validator.validateForReturnValue = .tooLong

    await viewModel.send(.updateForm(NonComplianceFormCheckpointUpdate(field: field, value: "test")))

    #expect(try #require(resultState(of: viewModel)).validations[field] == .tooLong)
  }

  @Test
  func isSendingEnabled_allMandatoryFieldsValid_isTrue() throws {

    viewModel.description = "test"
    viewModel.email = "test"

    #expect(try #require(resultState(of: viewModel)).isSendingEnabled)
  }

  @Test
  func isSendingEnabled_oneFieldInvalid_isFalse() throws {

    viewModel.description = "test"
    validator.validateForReturnValue = .malformed
    viewModel.email = "test"

    #expect(try #require(resultState(of: viewModel)).isSendingEnabled == false)
  }

  @Test
  func updateForm_setsOnlyTheUpdatedField() async {

    await viewModel.send(.updateForm(NonComplianceFormCheckpointUpdate(field: .reference, value: "https://example.ch")))

    #expect(viewModel.reference == "https://example.ch")
    #expect(viewModel.description == "")
    #expect(viewModel.email == "")
  }

  @Test
  func sendReport_submitsTheReportTypeTextAndSubjectAndFinishes() async throws {
    let viewModel = NonComplianceFormViewModel(reportType: .illegalContentOrPurpose, subject: Self.subject(actor: Self.actorDisplayMock))
    viewModel.description = "a description"
    viewModel.reference = "https://example.ch"
    viewModel.email = "reporter@example.com"

    await viewModel.send(.sendReport)

    let arguments = try #require(submitUseCase.callAsFunctionTypeDescriptionContextEmailSubjectReceivedArguments)
    #expect(arguments.type == .illegalContentOrPurpose)
    #expect(arguments.description == "a description")
    #expect(arguments.context == "https://example.ch")
    #expect(arguments.email == "reporter@example.com")
    #expect(arguments.subject == Self.subject(actor: Self.actorDisplayMock))
    #expect(viewModel.state == .final)
  }

  @Test
  func sendReport_handsOverWhatTheHolderTyped() async throws {
    viewModel.description = "a description"
    viewModel.reference = "a reference"

    await viewModel.send(.sendReport)

    let arguments = try #require(submitUseCase.callAsFunctionTypeDescriptionContextEmailSubjectReceivedArguments)
    #expect(arguments.description == "a description")
    #expect(arguments.context == "a reference")
    #expect(arguments.email == "")
  }

  @Test
  func sendReport_submitFails_routesToTheErrorDestination() async {
    submitUseCase.callAsFunctionTypeDescriptionContextEmailSubjectThrowableError = TestingError.error

    await viewModel.send(.sendReport)

    guard case .error = viewModel.destination else {
      Issue.record("Expected the error destination, got \(String(describing: viewModel.destination))")
      return
    }

    #expect(true)
    #expect(viewModel.state != .final)
  }

  // MARK: Private

  private static let actorDisplayMock = NonComplianceActorDisplay(name: "name", image: Data("image".utf8))

  private let validator = NonComplianceFormValidatorProtocolSpy()
  private let submitUseCase = SubmitNonComplianceReportUseCaseProtocolSpy()
  private let viewModel: NonComplianceFormViewModel

  private static func subject(actor: NonComplianceActorDisplay?) -> NonComplianceReportSubject {
    NonComplianceReportSubject(evidence: .verifier(.Mock.default), actorDisplay: actor)
  }

  private func resultState(of viewModel: NonComplianceFormViewModel) -> NonComplianceFormViewState.Result? {
    guard case .result(let result) = viewModel.state else { return nil }
    return result
  }
}
