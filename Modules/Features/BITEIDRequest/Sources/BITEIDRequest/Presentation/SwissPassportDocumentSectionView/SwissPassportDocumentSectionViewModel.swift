import BITEIDRequestShared
import FactoryKit
import SwiftUI

@MainActor
@Observable
final class SwissPassportDocumentSectionViewModel {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    self.documentSelection = documentSelection
  }

  // MARK: Internal

  var destination: EIDRequestDestinations?

  func usePassport() {
    context.identityType = .passport
    destination = .dataPrivacyView
  }

  func orderOnSite() {
    destination = .onSiteProcess(documentSelection)
  }

  // MARK: Private

  private let documentSelection: DocumentSelection

  @ObservationIgnored @Injected(\.eidRequestContext) private var context
}
