import FactoryKit
import SwiftUI

struct ActivityDetailDestinationsView: View {

  // MARK: Lifecycle

  init(destination: ActivityDetailDestinations) {
    self.destination = destination
  }

  // MARK: Internal

  var body: some View {
    switch destination {
    case .activityDetail(let activityId):
      ActivityDetailView(activityId)
    case .external(let externalDestination):
      activityDetailExternalViewProvider?.view(for: externalDestination)
    }
  }

  // MARK: Private

  private let destination: ActivityDetailDestinations

  @Injected(\.activityDetailExternalViewProvider) private var activityDetailExternalViewProvider
}
