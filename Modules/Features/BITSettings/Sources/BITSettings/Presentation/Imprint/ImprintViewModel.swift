import BITAnalytics
import BITAppInfo
import BITCore
import FactoryKit
import Foundation

// MARK: - ImprintViewModel

@MainActor
@Observable
class ImprintViewModel: ViewModel {

  // MARK: Internal

  var appVersion = "0.0.0"
  var buildNumber = "0"

  func onAppear() {
    do {
      appVersion = try getAppVersionUseCase().rawValue
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetVersion(error: error))
    }
    do {
      buildNumber = try String(getBuildNumberUseCase())
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetBuildNumber(error: error))
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.getAppVersionUseCase) private var getAppVersionUseCase
  @ObservationIgnored @Injected(\.getBuildNumberUseCase) private var getBuildNumberUseCase
  @ObservationIgnored @Injected(\.analytics) private var analytics

}

// MARK: ImprintViewModel.AnalyticsErrorEvent

extension ImprintViewModel {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .couldNotGetBuildNumber(let error),
           .couldNotGetVersion(let error):
        error
      }
    }

    case couldNotGetVersion(error: Error)
    case couldNotGetBuildNumber(error: Error)
  }
}
