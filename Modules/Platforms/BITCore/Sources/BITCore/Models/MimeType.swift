import Foundation

// MARK: - MimeType

public enum MimeType: String, CaseIterable, Sendable {
  case png = "image/png"
  case jpeg = "image/jpeg"
  case json = "application/json"
  case jwt = "application/jwt"
  case sdJwt = "application/sd-jwt"
}
