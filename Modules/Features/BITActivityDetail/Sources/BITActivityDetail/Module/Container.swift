import BITActivity
import FactoryKit
import Foundation
import NavigatorUI

extension Container {

  // MARK: Public

  public var activityDetailExternalViewProvider: Factory<(any NavigationViewProviding<ActivityDetailExternalDestinations>)?> {
    self { nil }
  }

  // MARK: Internal

  @MainActor
  var activityDetailViewModel: ParameterFactory<UUID, ActivityDetailViewModel> {
    self { ActivityDetailViewModel($0) }
  }
}
