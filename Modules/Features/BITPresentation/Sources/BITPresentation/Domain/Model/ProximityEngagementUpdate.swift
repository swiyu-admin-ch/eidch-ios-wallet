import BITOpenID
import Foundation

// MARK: - ProximityEngagementUpdate

public enum ProximityEngagementUpdate: Sendable {
  case qrCode(String)
  case request(authorizationRequest: String, origin: String?)
}
