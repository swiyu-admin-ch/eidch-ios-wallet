import NavigatorUI
import SwiftUI

public enum AppInfoDestinations: NavigationDestination {
  case notice(Notice)

  // MARK: Public

  public var method: NavigationMethod {
    switch self {
    case .notice:
      .push
    }
  }

  public var body: some View {
    switch self {
    case .notice(let notice):
      NoticeView(notice: notice)
    }
  }
}
