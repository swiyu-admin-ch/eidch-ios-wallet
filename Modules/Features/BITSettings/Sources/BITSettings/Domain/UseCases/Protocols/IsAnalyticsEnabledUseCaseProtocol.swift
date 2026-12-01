import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol IsAnalyticsEnabledUseCaseProtocol {
  func callAsFunction() -> Bool
}
