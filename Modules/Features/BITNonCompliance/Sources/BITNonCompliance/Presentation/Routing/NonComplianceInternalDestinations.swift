import BITTheming
import NavigatorUI
import SwiftUI

enum NonComplianceInternalDestinations: NavigationDestination {
  case form(reportType: NonComplianceReportType, subject: NonComplianceReportSubject)
  case textEntry(field: NonComplianceFormField, value: String)
  case error(NonComplianceErrorType)

  // MARK: Internal

  var method: NavigationMethod {
    .push
  }

  var body: some View {
    switch self {
    case .form(let reportType, let subject):
      NonComplianceFormView(reportType: reportType, subject: subject)
    case .textEntry(let field, let value):
      NonComplianceTextEntryView(field: field, initialValue: value)
    case .error(let type):
      ErrorView(dataset: type.errorDataset)
    }
  }
}
