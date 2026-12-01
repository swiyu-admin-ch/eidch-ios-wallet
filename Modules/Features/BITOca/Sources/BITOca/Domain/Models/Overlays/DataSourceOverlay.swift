import BITClaimsPathPointer

// MARK: - DataSourceOverlay

public protocol DataSourceOverlay: Overlay {
  var format: String { get }
  var attributeSources: [AttributeKey: ClaimsPathPointer] { get }
}

// MARK: - DataSourceOverlay2x0

public struct DataSourceOverlay2x0: DataSourceOverlay {
  public let type = OverlaySpecType.dataSource2_0
  public let captureBaseDigest: String
  public let format: String
  public let attributeSources: [AttributeKey: ClaimsPathPointer]

  enum CodingKeys: String, CodingKey {
    case captureBaseDigest = "capture_base"
    case format
    case attributeSources = "attribute_sources"
  }
}
