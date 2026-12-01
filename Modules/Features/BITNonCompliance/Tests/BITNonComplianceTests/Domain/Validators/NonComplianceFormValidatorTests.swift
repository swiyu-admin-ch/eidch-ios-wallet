import FactoryKit
import FactoryTesting
import Testing
@testable import BITNonCompliance

@Suite(.container)
struct NonComplianceFormValidatorTests {

  // MARK: Lifecycle

  init() {
    Container.shared.descriptionFormFieldMinimumLength.register { Self.minimumDescriptionLength }
    Container.shared.descriptionFormFieldMaximumLength.register { Self.maximumDescriptionLength }
    Container.shared.referenceFormFieldMaximumLength.register { Self.maximumReferenceLength }

    validator = NonComplianceFormValidator()
  }

  // MARK: Internal

  @Test
  func validate_emptyEmail_isValid() {
    #expect(validator.validate("", for: .email) == .valid)
  }

  @Test(arguments: [
    "abc@def.com",
    "a@b.io",
    "user.name@example.org",
    "user_name123@example.org",
    "user+alias@example.org",
    "user.name@sub.domain.example.org",
    "USER@EXAMPLE.ORG",
  ])
  func validate_wellFormedEmail_isValid(email: String) {
    #expect(validator.validate(email, for: .email) == .valid)
  }

  @Test(arguments: [
    "justText",
    "@example.org",
    "user@.org",
    "user@example",
    "user@@example.com",
    "user@example.c",
    "user name@example.org",
    "user@example,org",
  ])
  func validate_malformedEmail_isMalformed(email: String) {
    #expect(validator.validate(email, for: .email) == .malformed)
  }

  @Test(arguments: minimumDescriptionLength..<maximumDescriptionLength)
  func validate_descriptionWithinItsBounds_isValid(length: Int) {
    #expect(validator.validate(String(repeating: "x", count: length), for: .description) == .valid)
  }

  @Test(arguments: 0..<minimumDescriptionLength)
  func validate_descriptionBelowItsMinimum_isTooShort(length: Int) {
    #expect(validator.validate(String(repeating: "x", count: length), for: .description) == .tooShort)
  }

  @Test
  func validate_descriptionAtItsMaximum_isMaximumReached() {
    let description = String(repeating: "x", count: Self.maximumDescriptionLength)

    #expect(validator.validate(description, for: .description) == .maximumReached)
  }

  @Test
  func validate_descriptionAboveItsMaximum_isTooLong() {
    let description = String(repeating: "x", count: Self.maximumDescriptionLength + 1)

    #expect(validator.validate(description, for: .description) == .tooLong)
  }

  @Test(arguments: [0, maximumReferenceLength])
  func validate_referenceWithinItsBounds_isValid(length: Int) {
    #expect(validator.validate(String(repeating: "x", count: length), for: .reference) == .valid)
  }

  @Test
  func validate_referenceAboveItsMaximum_isTooLong() {
    let reference = String(repeating: "x", count: Self.maximumReferenceLength + 1)

    #expect(validator.validate(reference, for: .reference) == .tooLong)
  }

  // MARK: Private

  private static let minimumDescriptionLength = 5
  private static let maximumDescriptionLength = 10
  private static let maximumReferenceLength = 8

  private let validator: NonComplianceFormValidator
}
