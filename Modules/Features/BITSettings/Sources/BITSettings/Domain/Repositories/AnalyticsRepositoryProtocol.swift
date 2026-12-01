import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AnalyticsRepositoryProtocol: Sendable {
  func allowAnalytics(_ allow: Bool) async
  func isAnalyticsAllowed() -> Bool
}
