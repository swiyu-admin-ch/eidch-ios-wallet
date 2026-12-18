import Foundation

public enum ActivityType: String, Codable, Sendable {
  case presentationAccepted
  case presentationDeclined
  case issuance
}
