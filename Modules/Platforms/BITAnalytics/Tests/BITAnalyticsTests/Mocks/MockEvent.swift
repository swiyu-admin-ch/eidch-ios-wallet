import BITAnalytics

// MARK: - MockEvent

struct MockEvent: AnalyticsEventProtocol {
  var parameter1: String

  func parameters(_ provider: AnalyticsProviderProtocol.Type) -> Parameters {
    [:]
  }
}
