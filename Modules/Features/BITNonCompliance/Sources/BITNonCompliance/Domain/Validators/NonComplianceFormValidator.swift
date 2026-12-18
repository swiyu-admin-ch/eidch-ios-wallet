// swiftlint:disable:next no_l10n_in_domain
import BITL10n
import FactoryKit
import Foundation
import Spyable

// MARK: - NonComplianceFormValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol NonComplianceFormValidatorProtocol {
  func validate(_ value: String, for field: NonComplianceFormField) -> NonComplianceFormFieldValidation
}

// MARK: - NonComplianceFormValidator

class NonComplianceFormValidator: NonComplianceFormValidatorProtocol {

  // MARK: Internal

  func validate(_ value: String, for field: NonComplianceFormField) -> NonComplianceFormFieldValidation {
    switch field {
    case .description: validateDescription(value)
    case .reference: validateReference(value)
    case .email: validateEmail(value)
    }
  }

  // MARK: Private

  private nonisolated(unsafe) static let emailRegex = #/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/#

  @Injected(\.descriptionFormFieldMaximumLength) private var descriptionFormFieldMaximumLength
  @Injected(\.descriptionFormFieldMinimumLength) private var descriptionFormFieldMinimumLength
  @Injected(\.referenceFormFieldMaximumLength) private var referenceFormFieldMaximumLength

  private func validateDescription(_ value: String) -> NonComplianceFormFieldValidation {
    if value.count < descriptionFormFieldMinimumLength {
      .tooShort
    } else if value.count > descriptionFormFieldMaximumLength {
      .tooLong
    } else if value.count == descriptionFormFieldMaximumLength {
      .maximumReached
    } else {
      .valid
    }
  }

  private func validateReference(_ value: String) -> NonComplianceFormFieldValidation {
    value.count > referenceFormFieldMaximumLength ? .tooLong : .valid
  }

  private func validateEmail(_ value: String) -> NonComplianceFormFieldValidation {
    if value.isEmpty || value.wholeMatch(of: Self.emailRegex) != nil {
      .valid
    } else {
      .malformed
    }
  }

}
