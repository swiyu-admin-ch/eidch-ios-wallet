import FactoryKit
import NavigatorUI

@MainActor
extension Container {

  var homeViewModel: Factory<HomeViewModel> {
    self { HomeViewModel() }
  }
}

extension Container {
  public var isBetaIdEnabled: Factory<Bool> {
    self { false }
  }

  public var homeExternalViewProvider: Factory<(any NavigationViewProviding<HomeExternalDestinations>)?> {
    self { nil }
  }
}
