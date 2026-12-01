import BITCore
import BITL10n
import FactoryKit
import Observation
import UIKit

// MARK: - NonComplianceTextEntryViewModel

@MainActor
@Observable
final class NonComplianceTextEntryViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  init(field: NonComplianceFormField, initialValue: String) {
    self.field = field
    value = initialValue
    super.init()
    validation = nonComplianceFormValidator.validate(initialValue, for: field)
  }

  // MARK: Internal

  private(set) var validation = NonComplianceFormFieldValidation.valid
  private(set) var validationAnnouncement: String?

  var title: String {
    field.title
  }

  var titleAlt: String {
    field.titleAlt
  }

  var placeholder: String {
    field.placeholder
  }

  var maximumLength: Int? {
    field.maximumLength
  }

  var hint: NonComplianceFormFieldHint? {
    if validation == .valid, hasReachedMaximum, field == .description {
      return .info(L10n.nonComplianceReportFormDescriptionBelowMaximumNote)
    }
    return field.hint(for: validation)
  }

  var checkpointUpdate: NonComplianceFormCheckpointUpdate {
    NonComplianceFormCheckpointUpdate(field: field, value: value)
  }

  var value: String {
    didSet {
      guard value != oldValue else { return }

      let wasValid = isValid
      validation = nonComplianceFormValidator.validate(value, for: field)
      if let feedback = feedbackForValidityChange(wasValid: wasValid) {
        vibrate(feedback)
      }
      updateHasReachedMaximum()
      scheduleValidationAnnouncement()
    }
  }

  /// Mandatory fields must pass every rule; optional ones only have to stay within their limit.
  var isValid: Bool {
    nonComplianceMandatoryFields.contains(field) ? validation.isAccepted : validation != .tooLong
  }

  func announceHint() {
    scheduleValidationAnnouncement()
  }

  func feedbackForValidityChange(wasValid: Bool) -> UINotificationFeedbackGenerator.FeedbackType? {
    guard wasValid != isValid else { return nil }

    return isValid ? .success : .error
  }

  // MARK: Private

  private let field: NonComplianceFormField

  @ObservationIgnored @Injected(\.nonComplianceFormValidator) private var nonComplianceFormValidator
  @ObservationIgnored @Injected(\.nonComplianceMandatoryFields) private var nonComplianceMandatoryFields
  @ObservationIgnored @Injected(\.nonComplianceValidationAnnouncementDebounceDuration) private var validationAnnouncementDebounceDuration

  private var hasReachedMaximum = false

  @ObservationIgnored private var validationAnnouncementTask: Task<Void, Never>?

  private func updateHasReachedMaximum() {
    switch validation {
    case .maximumReached,
         .tooLong: hasReachedMaximum = true
    case .malformed,
         .tooShort: hasReachedMaximum = false
    case .valid: break
    }
  }

  private func scheduleValidationAnnouncement() {
    validationAnnouncementTask?.cancel()
    validationAnnouncementTask = Task { [weak self, debounce = validationAnnouncementDebounceDuration] in
      try? await Task.sleep(for: debounce)
      guard let self, !Task.isCancelled else { return }

      validationAnnouncement = hint?.message
    }
  }
}
