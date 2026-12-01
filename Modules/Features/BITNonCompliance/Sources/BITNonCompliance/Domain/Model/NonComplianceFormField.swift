import Foundation

// MARK: - NonComplianceFormField

enum NonComplianceFormField: CaseIterable, Hashable {
  case description
  case reference
  case email
}

extension NonComplianceFormField {
  static var mandatoryFields: [NonComplianceFormField] {
    [.description]
  }

  var isMultiline: Bool {
    switch self {
    case .description,
         .reference: true
    case .email: false
    }
  }
}
