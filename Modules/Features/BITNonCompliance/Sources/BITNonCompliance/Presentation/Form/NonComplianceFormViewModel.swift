import BITCore
import FactoryKit
import SwiftUI

@MainActor
@Observable
final class NonComplianceFormViewModel: ViewModel {

  // MARK: Lifecycle

  init(reportType: NonComplianceReportType, subject: NonComplianceReportSubject) {
    self.reportType = reportType
    self.subject = subject
    state = .result(NonComplianceFormViewState.Result(
      actorImage: subject.actorDisplay?.image,
      actorName: subject.actorDisplay?.name,
      isSendingEnabled: false,
      validations: [:]))
    super.init()
    validateAllFields()
  }

  // MARK: Internal

  enum Event {
    case updateForm(NonComplianceFormCheckpointUpdate)
    case sendReport
  }

  private(set) var state: NonComplianceFormViewState
  var destination: NonComplianceInternalDestinations?

  var description = "" {
    didSet {
      validate(.description, value: description)
    }
  }

  var reference = "" {
    didSet {
      validate(.reference, value: reference)
    }
  }

  var email = "" {
    didSet {
      validate(.email, value: email)
    }
  }

  var title: String {
    reportType.title
  }

  var sensitiveDataWarning: String? {
    reportType.sensitiveDataWarning
  }

  func send(_ event: Event) async {
    switch event {
    case .updateForm(let update): updateForm(update)
    case .sendReport: await sendReport()
    }
  }

  // MARK: Private

  private let reportType: NonComplianceReportType
  private let subject: NonComplianceReportSubject

  @ObservationIgnored @Injected(\.nonComplianceFormValidator) private var nonComplianceFormValidator
  @ObservationIgnored @Injected(\.submitNonComplianceReportUseCase) private var submitNonComplianceReportUseCase

  private func updateForm(_ update: NonComplianceFormCheckpointUpdate) {
    switch update.field {
    case .description: description = update.value
    case .reference: reference = update.value
    case .email: email = update.value
    }
  }

  private func sendReport() async {
    do {
      try await submitNonComplianceReportUseCase(
        type: reportType,
        description: description,
        context: reference,
        email: email,
        subject: subject)
      state = .final
    } catch {
      let event = log(error)
      onError(event)
    }
  }

  private func onError(_ errorEvent: AppErrorEvent) {
    destination = .error(NonComplianceErrorType.retry(errorEvent, { navigator in
      navigator.pop()
    }))
  }

  private func validateAllFields() {
    validate(.description, value: description)
    validate(.email, value: email)
  }

  private func validate(_ field: NonComplianceFormField, value: String) {
    guard case .result(var resultState) = state else { return }

    var validations = resultState.validations
    validations[field] = nonComplianceFormValidator.validate(value, for: field)
    resultState = resultState.changing(\.validations, to: validations)
    resultState = resultState.changing(\.isSendingEnabled, to: isSendingEnabled(with: validations))
    state = .result(resultState)
  }

  private func isSendingEnabled(with validations: [NonComplianceFormField: NonComplianceFormFieldValidation]) -> Bool {
    validations.map(\.key).contains(NonComplianceFormField.mandatoryFields) && validations.allSatisfy(\.value.isAccepted)
  }
}
