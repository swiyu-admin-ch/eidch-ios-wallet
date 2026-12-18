import SwiftUI

@MainActor
@Observable
final class OnSiteProcessIntroductionViewModel {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    self.documentSelection = documentSelection
  }

  // MARK: Internal

  var destination: EIDRequestDestinations?

  func orderOnSite() {
    destination = .onSiteProcess(documentSelection)
  }

  // MARK: Private

  private let documentSelection: DocumentSelection

}
