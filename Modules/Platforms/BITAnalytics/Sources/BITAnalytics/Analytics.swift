import Foundation
import Spyable

// MARK: - AnalyticsProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AnalyticsProtocol: Sendable {
  var providers: [AnalyticsProviderProtocol] { get }
  func register(_ provider: any AnalyticsProviderProtocol)
  func applyUserPrivacyPolicy(_ isEnabled: Bool) async

  func log(event: AnalyticsEventProtocol)
  func log(errorEvent: AnalyticsErrorEventProtocol)
  func log(error: Error)
}

// MARK: - Analytics

final class Analytics: AnalyticsProtocol, @unchecked Sendable {

  private(set) var isAnalyticsEnabled = false
  private(set) var providers = [AnalyticsProviderProtocol]()

  func log(event: AnalyticsEventProtocol) {
    guard isAnalyticsEnabled else {
      return
    }

    for provider in providers {
      provider.log(event)
    }
  }

  func log(errorEvent: AnalyticsErrorEventProtocol) {
    guard isAnalyticsEnabled else {
      return
    }

    for provider in providers {
      provider.log(errorEvent)
    }
  }

  func log(error: Error) {
    guard isAnalyticsEnabled else {
      return
    }

    for provider in providers {
      provider.log(error)
    }
  }

  func register(_ provider: any AnalyticsProviderProtocol) {
    guard !providers.contains(where: { type(of: provider).identifier == type(of: $0).identifier }) else { return }
    providers.append(provider)
  }

  func applyUserPrivacyPolicy(_ isEnabled: Bool) async {
    isAnalyticsEnabled = isEnabled

    for provider in providers {
      await provider.applyUserPrivacyPolicy(isEnabled)
    }
  }

}
