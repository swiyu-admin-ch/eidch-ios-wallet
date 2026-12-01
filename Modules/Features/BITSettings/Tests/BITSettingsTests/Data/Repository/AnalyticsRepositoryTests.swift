
import FactoryKit
import FactoryTesting
import Foundation
import Spyable
import Testing
@testable import BITAnalytics
@testable import BITSettings

@Suite(.container)
struct AnalyticsRepositoryTests {

  // MARK: Lifecycle

  init() {
    Container.shared.reset()
    UserDefaults.standard.removeObject(forKey: analyticsEnabledKey)

    let analytics = AnalyticsProtocolSpy()
    Container.shared.analytics.register { analytics }

    self.analytics = analytics
    repository = AnalyticsRepository()
  }

  // MARK: Internal

  @Test
  func allowAnalytics_isTrue_success() async {
    await repository.allowAnalytics(true)

    #expect(repository.isAnalyticsAllowed() == true)

    #expect(analytics.registerCallsCount == 1)
    #expect(analytics.registerReceivedProvider is DynatraceProvider)

    #expect(analytics.applyUserPrivacyPolicyCallsCount == 1)
    #expect(analytics.applyUserPrivacyPolicyReceivedIsEnabled == true)
  }

  @Test
  func allowAnalytics_isFalse_success() async {
    await repository.allowAnalytics(false)

    #expect(repository.isAnalyticsAllowed() == false)

    #expect(!analytics.registerCalled)

    #expect(analytics.applyUserPrivacyPolicyCallsCount == 1)
    #expect(analytics.applyUserPrivacyPolicyReceivedIsEnabled == false)
  }

  @Test(arguments: [true, false])
  func isAnalyticsAllowed_success(_ value: Bool) {
    UserDefaults.standard.set(value, forKey: analyticsEnabledKey)

    #expect(repository.isAnalyticsAllowed() == value)
  }

  // MARK: Private

  private let analytics: AnalyticsProtocolSpy
  private let repository: AnalyticsRepository

  private let analyticsEnabledKey = "isAnalyticsUsageAllowed"
}
