import BITActivity
import FactoryKit
import Foundation

extension Container {

  // MARK: Public

  public var isNonComplianceReportEnabled: Factory<Bool> {
    self { false }
  }

  public var nonComplianceBaseURL: Factory<URL> {
    self {
      guard let url = URL(string: "https://noncompliance.trust-infra.swiyu.admin.ch/non-compliance-service/") else {
        fatalError("No valid URL for Non-Compliance base url")
      }
      return url
    }
  }

  public var nonComplianceRepository: Factory<NonComplianceRepositoryProtocol> {
    self { NonComplianceRepository() }
  }

  public var actorComplianceReaderImplementation: Factory<ActorComplianceReaderProtocol> {
    self { ActorComplianceReader() }
  }

  // MARK: Internal

  var nonComplianceFormValidator: Factory<NonComplianceFormValidatorProtocol> {
    self { NonComplianceFormValidator() }
  }

  var submitNonComplianceReportUseCase: Factory<SubmitNonComplianceReportUseCaseProtocol> {
    self { SubmitNonComplianceReportUseCase() }
  }

  var descriptionFormFieldMinimumLength: Factory<Int> {
    self { 20 }
  }

  var descriptionFormFieldMaximumLength: Factory<Int> {
    self { 500 }
  }

  var referenceFormFieldMaximumLength: Factory<Int> {
    self { 500 }
  }

  var nonComplianceMandatoryFields: Factory<[NonComplianceFormField]> {
    self { [.description] }
  }

  var nonComplianceValidationAnnouncementDebounceDuration: Factory<Duration> {
    self { .milliseconds(300) }
  }

  var nonComplianceJsonEncoder: Factory<JSONEncoder> {
    self { JSONEncoder(dateEncodingStrategy: .iso8601) }
  }

  @MainActor
  var nonComplianceReportTypeSelectionViewModel: ParameterFactory<NonComplianceReportSubject, NonComplianceReportTypeSelectionViewModel> {
    self { @MainActor in NonComplianceReportTypeSelectionViewModel(subject: $0) }
  }

  @MainActor
  var nonComplianceFormViewModel: ParameterFactory<(reportType: NonComplianceReportType, subject: NonComplianceReportSubject), NonComplianceFormViewModel> {
    self { @MainActor in NonComplianceFormViewModel(reportType: $0, subject: $1) }
  }

  @MainActor
  var nonComplianceTextEntryViewModel: ParameterFactory<(field: NonComplianceFormField, initialValue: String), NonComplianceTextEntryViewModel> {
    self { @MainActor in NonComplianceTextEntryViewModel(field: $0, initialValue: $1) }
  }
}
