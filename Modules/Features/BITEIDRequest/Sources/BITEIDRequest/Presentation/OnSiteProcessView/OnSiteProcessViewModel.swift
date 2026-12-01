import BITEIDRequestShared
import FactoryKit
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

  var isPassportBypassEnabled: Bool {
    documentSelection.isPassportBypassAvailable
  }

  func continueWithPassport() {
    context.identityType = .passport
    destination = .dataPrivacyView
  }

  // MARK: Private

  private let documentSelection: DocumentSelection

  @ObservationIgnored @Injected(\.eidRequestContext) private var context
}
