// MARK: - NonComplianceFormFieldValidation

enum NonComplianceFormFieldValidation {
  case valid
  case tooShort
  case maximumReached
  case tooLong
  case malformed
}

extension NonComplianceFormFieldValidation {
  var isAccepted: Bool {
    self == .valid || self == .maximumReached
  }
}
