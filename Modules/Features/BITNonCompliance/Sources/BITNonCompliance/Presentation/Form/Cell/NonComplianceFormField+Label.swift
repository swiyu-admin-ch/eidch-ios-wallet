import BITL10n

extension NonComplianceFormField {

  // MARK: Internal

  var placeholder: String {
    switch self {
    case .description: L10n.tkNonComplianceReportFormDescriptionPlaceholder
    case .reference: L10n.nonComplianceReportFormReferenceCellBody
    case .email: L10n.tkNonComplianceReportFormContactPlaceholder
    }
  }

  var title: String {
    switch self {
    case .description: L10n.tkNonComplianceReportFormDescriptionTitle
    case .reference: L10n.nonComplianceReportFormReferenceCellTitle
    case .email: L10n.tkNonComplianceReportFormContactTitle
    }
  }

  var titleAlt: String {
    switch self {
    case .description: L10n.tkNonComplianceReportFormDescriptionTitleAlt
    case .reference: L10n.nonComplianceReportFormReferenceCellTitle
    case .email: L10n.tkNonComplianceReportFormContactTitle
    }
  }

  func hint(for validation: NonComplianceFormFieldValidation?) -> NonComplianceFormFieldHint? {
    switch self {
    case .description: descriptionHint(for: validation)
    case .reference: referenceHint(for: validation)
    case .email: emailHint(for: validation)
    }
  }

  // MARK: Private

  private func descriptionHint(for validation: NonComplianceFormFieldValidation?) -> NonComplianceFormFieldHint? {
    switch validation {
    case .valid: .info(L10n.nonComplianceReportFormDescriptionMinimumReachedNote)
    case .tooShort: .error(L10n.tkNonComplianceReportFormDescriptionFooter)
    case .maximumReached: .info(L10n.nonComplianceReportFormDescriptionMaximumReachedNote)
    case .tooLong: .error(L10n.tkNonComplianceReportFormDescriptionMaxCharacterFooter)
    case .malformed,
         .none: nil
    }
  }

  private func referenceHint(for validation: NonComplianceFormFieldValidation?) -> NonComplianceFormFieldHint? {
    switch validation {
    case .tooLong: .error(L10n.tkNonComplianceReportFormDescriptionMaxCharacterFooter)
    case .malformed,
         .maximumReached,
         .none,
         .tooShort,
         .valid: nil
    }
  }

  private func emailHint(for validation: NonComplianceFormFieldValidation?) -> NonComplianceFormFieldHint? {
    switch validation {
    case .malformed: .error(L10n.tkNonComplianceReportFormContactValidation)
    case .maximumReached,
         .none,
         .tooLong,
         .tooShort,
         .valid: nil
    }
  }
}
