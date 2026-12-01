import BITCore
import Foundation
import JWSETKit

extension JSONWebValidationError: @retroactive AppError {
  public var code: String {
    switch self {
    case .tokenExpired: "WV000"
    case .tokenInvalidBefore: "WV001"
    case .audienceNotIntended: "WV002"
    case .missingRequiredField: "WV003"
    case .duplicateDisclosureDigest: "WV004"
    case .orphanDisclosure: "WV005"
    case .keyBindingRequired: "WV006"
    case .invalidKeyBinding: "WV007"
    }
  }

  public var failureReason: String? {
    switch self {
    case .tokenExpired: "JWT has expired"
    case .tokenInvalidBefore: "JWT is not yet valid"
    case .audienceNotIntended(let audience): "Audience '\(audience)' is not intended for the JWT"
    case .missingRequiredField(let key): "Required field '\(key)' is missing on JWT"
    case .duplicateDisclosureDigest: "Duplicate disclosure digest found in SD-JWT"
    case .orphanDisclosure: "Disclosure has no matching digest reference in SD-JWT payload"
    case .keyBindingRequired: "Key binding JWT is required but not present"
    case .invalidKeyBinding: "Key binding JWT validation failed"
    }
  }

  public static func == (lhs: JSONWebValidationError, rhs: JSONWebValidationError) -> Bool {
    switch (lhs, rhs) {
    case (.audienceNotIntended, .audienceNotIntended),
         (.duplicateDisclosureDigest, .duplicateDisclosureDigest),
         (.invalidKeyBinding, .invalidKeyBinding),
         (.keyBindingRequired, .keyBindingRequired),
         (.missingRequiredField, .missingRequiredField),
         (.orphanDisclosure, .orphanDisclosure),
         (.tokenExpired, .tokenExpired),
         (.tokenInvalidBefore, .tokenInvalidBefore):
      true
    default:
      false
    }
  }
}
