import BITEIDRequestShared
import FactoryKit
import SwiftUI

@MainActor
@Observable
final class DocumentSelectionViewModel {

  // MARK: Internal

  var destination: EIDRequestDestinations?

  func didSelect(_ documentSelection: DocumentSelection) {
    context.identityType = documentSelection.identityType

    destination = switch documentSelection.nfcCapability {
    case .always: .dataPrivacyView
    case .maybe: .chipSymbolConfirmation(documentSelection)
    case .never: .onSiteProcessIntroduction(documentSelection)
    }
  }

  func mrzMockData() {
    destination = .mrzMockData
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.eidRequestContext) private var context
}
