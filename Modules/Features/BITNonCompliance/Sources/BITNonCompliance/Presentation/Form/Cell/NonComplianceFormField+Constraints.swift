import BITL10n
import FactoryKit

extension NonComplianceFormField {
  var maximumLength: Int? {
    switch self {
    case .description: Container.shared.descriptionFormFieldMaximumLength()
    case .reference: Container.shared.referenceFormFieldMaximumLength()
    case .email: nil
    }
  }

  var minimumLength: Int? {
    switch self {
    case .description: Container.shared.descriptionFormFieldMinimumLength()
    case .email,
         .reference: nil
    }
  }
}
