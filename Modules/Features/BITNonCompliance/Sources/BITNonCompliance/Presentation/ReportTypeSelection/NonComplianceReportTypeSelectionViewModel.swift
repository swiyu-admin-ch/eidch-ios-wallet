import BITCore
import NavigatorUI
import SwiftUI

// MARK: - NonComplianceReportTypeSelectionViewModel

@MainActor
@Observable
class NonComplianceReportTypeSelectionViewModel: ViewModel {

  // MARK: Lifecycle

  init(subject: NonComplianceReportSubject) {
    rows = subject.evidence.reportTypes.map {
      ReportTypeRow(reportType: $0, destination: .form(reportType: $0, subject: subject))
    }
  }

  // MARK: Internal

  struct ReportTypeRow: Identifiable {
    let reportType: NonComplianceReportType
    let destination: NonComplianceInternalDestinations

    var id: String {
      reportType.id
    }

    var title: String {
      reportType.title
    }

    var subtitle: String {
      reportType.body
    }
  }

  let rows: [ReportTypeRow]

  func close(_ navigator: Navigator) {
    navigator.returnToCheckpointSafely(NonComplianceCheckpoints.reportSubmitted, value: false)
  }
}
