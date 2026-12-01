import FactoryKit
import FactoryTesting
import Testing
@testable import BITL10n
@testable import BITNonCompliance
@testable import BITTestingCore

@MainActor
@Suite(.container)
struct NonComplianceTextEntryViewModelTests {

  // MARK: Lifecycle

  init() {
    let validator = NonComplianceFormValidatorProtocolSpy()
    validator.validateForReturnValue = .valid
    self.validator = validator

    let debounce = Self.debounceMock
    Container.shared.nonComplianceFormValidator.register { @MainActor in validator }
    Container.shared.nonComplianceValidationAnnouncementDebounceDuration.register { debounce }
  }

  // MARK: Internal

  @Test
  func init_validValue_adoptsTheValueAsValid() {
    let viewModel = makeViewModel()

    #expect(viewModel.value == Self.valueMock)
    #expect(viewModel.validation == .valid)
  }

  @Test
  func init_malformedValue_adoptsTheValueAsMalformed() {
    validator.validateForReturnValue = .malformed

    let viewModel = makeViewModel()

    #expect(viewModel.value == Self.valueMock)
    #expect(viewModel.validation == .malformed)
  }

  @Test
  func init_validatesAgainstTheFieldItEdits() {
    _ = makeViewModel(field: .reference)

    #expect(validator.validateForReceivedArguments?.field == .reference)
    #expect(validator.validateForReceivedArguments?.value == Self.valueMock)
  }

  @Test
  func init_invalidValue_doesNotAnnounce() async {
    validator.validateForReturnValue = .tooShort

    let viewModel = makeViewModel()

    await waitForDebounce()
    #expect(viewModel.validationAnnouncement == nil)
  }

  @Test
  func announceHint_tooShort_announcesTheErrorOnceThePauseElapses() async {
    validator.validateForReturnValue = .tooShort
    let viewModel = makeViewModel()

    viewModel.announceHint()
    #expect(viewModel.validationAnnouncement == nil)

    await waitForDebounce()
    #expect(viewModel.validationAnnouncement == L10n.tkNonComplianceReportFormDescriptionFooter)
  }

  @Test
  func setValue_dropsBelowTheMaximum_announcesTheBelowMaximumNote() async {
    validator.validateForReturnValue = .maximumReached
    let viewModel = makeViewModel(field: .description)

    viewModel.value = Self.updatedValueMock
    validator.validateForReturnValue = .valid
    viewModel.value = Self.valueMock
    await waitForDebounce()

    #expect(viewModel.hint == .info(L10n.nonComplianceReportFormDescriptionBelowMaximumNote))
    #expect(viewModel.validationAnnouncement == L10n.nonComplianceReportFormDescriptionBelowMaximumNote)
  }

  @Test
  func setValue_revalidatesTheNewValue() {
    let viewModel = makeViewModel()
    validator.validateForReturnValue = .tooLong

    viewModel.value = "updated"

    #expect(viewModel.value == "updated")
    #expect(viewModel.validation == .tooLong)
    #expect(validator.validateForReceivedArguments?.value == "updated")
  }

  @Test
  func hint_withinBounds_isMinimumReachedInfo() {
    #expect(makeViewModel().hint == .info(L10n.nonComplianceReportFormDescriptionMinimumReachedNote))
  }

  @Test
  func hint_tooShort_isError() {
    validator.validateForReturnValue = .tooShort

    #expect(makeViewModel().hint == .error(L10n.tkNonComplianceReportFormDescriptionFooter))
  }

  @Test
  func hint_maximumReached_isInfo() {
    validator.validateForReturnValue = .maximumReached

    #expect(makeViewModel().hint == .info(L10n.nonComplianceReportFormDescriptionMaximumReachedNote))
  }

  @Test
  func hint_tooLong_isError() {
    validator.validateForReturnValue = .tooLong

    #expect(makeViewModel().hint == .error(L10n.tkNonComplianceReportFormDescriptionMaxCharacterFooter))
  }

  @Test
  func setValue_invalid_announcesTheHintOnlyOnceEditingPauses() async {
    let viewModel = makeViewModel()
    validator.validateForReturnValue = .tooShort

    viewModel.value = "short"
    #expect(viewModel.validationAnnouncement == nil)

    await waitForDebounce()
    #expect(viewModel.validationAnnouncement == L10n.tkNonComplianceReportFormDescriptionFooter)
  }

  @Test
  func setValue_becomesValidAgain_announcesTheMinimumReached() async {
    validator.validateForReturnValue = .tooShort
    let viewModel = makeViewModel()

    viewModel.value = "short"
    await waitForDebounce()
    #expect(viewModel.validationAnnouncement == L10n.tkNonComplianceReportFormDescriptionFooter)

    validator.validateForReturnValue = .valid
    viewModel.value = Self.updatedValueMock
    await waitForDebounce()
    #expect(viewModel.validationAnnouncement == L10n.nonComplianceReportFormDescriptionMinimumReachedNote)
  }

  @Test
  func setValue_editedAgainBeforeThePauseElapses_postponesTheAnnouncement() async {
    let viewModel = makeViewModel()
    validator.validateForReturnValue = .tooShort

    viewModel.value = "short"
    await waitForDebounce(multiplier: 0.75)
    viewModel.value = "shorter"
    await waitForDebounce(multiplier: 0.5)

    #expect(viewModel.validationAnnouncement == nil)
  }

  @Test
  func feedback_becomesValid_isSuccess() {
    #expect(makeViewModel().feedbackForValidityChange(wasValid: false) == .success)
  }

  @Test
  func feedback_becomesInvalid_isError() {
    validator.validateForReturnValue = .tooShort

    #expect(makeViewModel().feedbackForValidityChange(wasValid: true) == .error)
  }

  @Test
  func feedback_validityUnchanged_isNil() {
    #expect(makeViewModel().feedbackForValidityChange(wasValid: true) == nil)
  }

  @Test(arguments: [NonComplianceFormFieldValidation.tooShort, .malformed, .tooLong])
  func isValid_mandatoryFieldWithAnInvalidValue_isNotValid(validation: NonComplianceFormFieldValidation) {
    validator.validateForReturnValue = validation

    #expect(!makeViewModel(field: .description).isValid)
  }

  @Test(arguments: [NonComplianceFormFieldValidation.valid, .maximumReached])
  func isValid_mandatoryFieldWithAnAcceptedValue_isValid(validation: NonComplianceFormFieldValidation) {
    validator.validateForReturnValue = validation

    #expect(makeViewModel(field: .description).isValid)
  }

  @Test(arguments: [NonComplianceFormFieldValidation.valid, .tooShort])
  func isValid_optionalFieldWithinItsLimit_isValid(validation: NonComplianceFormFieldValidation) {
    validator.validateForReturnValue = validation

    #expect(makeViewModel(field: .reference).isValid)
  }

  @Test
  func isValid_optionalFieldOverItsLimit_isNotValid() {
    validator.validateForReturnValue = .tooLong

    #expect(!makeViewModel(field: .reference).isValid)
  }

  // MARK: Private

  private static let debounceMock = Duration.milliseconds(400)

  private static let valueMock = "value"
  private static let updatedValueMock = "updated value"

  private let validator: NonComplianceFormValidatorProtocolSpy

  private func makeViewModel(field: NonComplianceFormField = .description) -> NonComplianceTextEntryViewModel {
    NonComplianceTextEntryViewModel(field: field, initialValue: Self.valueMock)
  }

  private func waitForDebounce(multiplier: Double = 1.5) async {
    try? await Task.sleep(for: Self.debounceMock * multiplier)
  }
}
