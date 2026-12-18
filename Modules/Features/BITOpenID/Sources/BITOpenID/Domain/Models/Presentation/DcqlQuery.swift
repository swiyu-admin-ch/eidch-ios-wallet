import AnyCodable
import BITAnalytics
import BITJsonCanonicalizer
import BITSwiyuShared
import FactoryKit
import Foundation

/// `query` is a Kotlin Multiplatform class that cannot be annotated here. It is decoded once in
/// `init(from:)` and never mutated afterwards, which is what makes the unchecked conformance sound.
public struct DcqlQuery: Codable, Equatable, @unchecked Sendable {

  // MARK: Lifecycle

  public init(from decoder: Decoder) throws {
    jsonData = try JSONEncoder().encode(AnyCodable(from: decoder))
    query = try DcqlSupport().decodeDcqlQuery(data: jsonData)
  }

  // MARK: Public

  public let query: KMP.DcqlQuery

  public static func == (lhs: Self, rhs: Self) -> Bool {
    lhs.query == rhs.query
  }

  public func encode(to encoder: Encoder) throws {
    let container = encoder.singleValueContainer()
    throw EncodingError.invalidValue(
      query,
      EncodingError.Context(
        codingPath: container.codingPath,
        debugDescription: "Failed to convert DCQL JSON string to Data"))

  }

  // MARK: Internal

  func matches(_ other: Self) -> Bool {
    do {
      return try canonicalizer.canonicalize(data: jsonData) == canonicalizer.canonicalize(data: other.jsonData)
    } catch {
      analytics.log(error: AnalyticsError.dcqlQueryCanonicalizationFailed(code: (error as? JsonCanonicalizerError)?.code))
      return false
    }
  }

  // MARK: Private

  private enum AnalyticsError: Error {
    case dcqlQueryCanonicalizationFailed(code: String?)
  }

  private let jsonData: Data

  @Injected(\.jsonCanonicalizer) private var canonicalizer
  @Injected(\.analytics) private var analytics
}
