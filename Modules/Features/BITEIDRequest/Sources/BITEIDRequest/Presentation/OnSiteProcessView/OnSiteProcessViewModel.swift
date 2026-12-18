import SwiftUI

@MainActor
@Observable
final class OnSiteProcessViewModel {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    self.documentSelection = documentSelection
  }

  // MARK: Internal

  var destination: EIDRequestDestinations?

  // MARK: Private

  private let documentSelection: DocumentSelection
}
