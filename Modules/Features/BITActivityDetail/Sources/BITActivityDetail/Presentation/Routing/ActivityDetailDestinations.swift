import BITActivity
import NavigatorUI
import SwiftUI

public enum ActivityDetailDestinations: NavigationDestination {
  case activityDetail(activityId: UUID)
  case external(ActivityDetailExternalDestinations)

  // MARK: Public

  public var method: NavigationMethod {
    switch self {
    case .activityDetail: .push
    case .external: .managedSheet
    }
  }

  public var body: some View {
    ActivityDetailDestinationsView(destination: self)
  }
}
