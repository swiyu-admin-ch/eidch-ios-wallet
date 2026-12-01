import BITCore
import Foundation

// MARK: - OcaError

public enum OcaError: String, AppError {
  case invalidJsonObject = "OO400"
  case invalidCESRHash = "OO401"
  case invalidRootCaptureBase = "OO402"
  case invalidCaptureBaseReferenceAttribute = "OO403"
  case captureBaseCycleError = "OO404"
  case invalidOverlayCaptureBaseDigest = "OO405"
  case invalidOverlayLanguageCode = "OO406"
  case invalidOverlayDataURI = "OO407"
  case invalidEntryOverlay = "OO408"

  // MARK: Public

  public var failureReason: String? {
    switch self {
    case .invalidJsonObject: "OCA bundle is not valid JSON"
    case .invalidCESRHash: "OCA bundle contains invalid CESR hashes"
    case .invalidRootCaptureBase: "OCA bundle has an invalid root capture base"
    case .invalidCaptureBaseReferenceAttribute: "OCA bundle has an invalid reference attribute"
    case .captureBaseCycleError: "OCA bundle contains capture base cycle"
    case .invalidOverlayCaptureBaseDigest: "OCA bundle contains overlay with invalid capture base digest"
    case .invalidOverlayLanguageCode: "OCA bundle contains an invalid language code in overlay"
    case .invalidOverlayDataURI: "OCA bundle contains an invalid data URI"
    case .invalidEntryOverlay: "OCA bundle contains an invalid entry overlay"
    }
  }
}
