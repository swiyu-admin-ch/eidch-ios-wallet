import SwiftUI

// MARK: - NonComplianceFormCellViewModel

struct NonComplianceFormCellViewModel {

  // MARK: Internal

  let field: NonComplianceFormField
  let value: Binding<String>
  let validation: NonComplianceFormFieldValidation?

  var hint: NonComplianceFormFieldHint? {
    field.hint(for: validation)
  }

  var fieldText: String {
    let currentValue = value.wrappedValue
    return currentValue.isEmpty ? field.placeholder : currentValue
  }
}
