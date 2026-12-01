import BITCore
import BITL10n
import BITTheming
import UIKit

// MARK: - NonComplianceErrorType

enum NonComplianceErrorType {
  case retry(AppErrorEvent, NavigatorAction)
}

// MARK: Hashable

extension NonComplianceErrorType: Hashable {

  static func == (lhs: NonComplianceErrorType, rhs: NonComplianceErrorType) -> Bool {
    switch (lhs, rhs) {
    case (.retry(let lhsError, _), .retry(let rhsError, _)):
      lhsError == rhsError
    }
  }

  func hash(into hasher: inout Hasher) {
    switch self {
    case .retry(let error, _):
      hasher.combine("retry")
      hasher.combine(error)
    }
  }

}

@MainActor
extension NonComplianceErrorType {
  var errorDataset: ErrorDataset {
    switch self {
    case .retry(let error, let action):
      ErrorDataset(
        [
          .title(L10n.tkErrorGenericPrimary),
          .body(L10n.tkErrorGenericSecondary),
          .captionButton(L10n.tkErrorGenericHelpLinkLabel) {
            guard let url = URL(string: L10n.tkErrorGenericHelpLinkValue) else { return }
            UIApplication.shared.open(url)
          },
          .captionErrorCode(error),
          .captionErrorDescription(error.error()),
        ],
        actions: [.primary(L10n.tkErrorGenericButtonPrimary, action)])
    }
  }
}
