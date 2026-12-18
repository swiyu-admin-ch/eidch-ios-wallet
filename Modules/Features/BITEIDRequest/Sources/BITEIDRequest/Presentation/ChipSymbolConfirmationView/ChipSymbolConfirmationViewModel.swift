import BITEIDRequestShared
import FactoryKit
import SwiftUI

// MARK: - ChipSymbolConfirmationViewModel

@MainActor
@Observable
final class ChipSymbolConfirmationViewModel {

  // MARK: Lifecycle

  init(documentSelection: DocumentSelection) {
    self.documentSelection = documentSelection
  }

  // MARK: Internal

  var destination: EIDRequestDestinations?

  var image: ImageAsset {
    documentSelection.chipImage
  }

  func confirm() {
    context.identityType = documentSelection.identityType
    destination = .dataPrivacyView
  }

  func deny() {
    destination = documentSelection.isPassportBypassAvailable
      ? .swissPassportDocumentSection(documentSelection)
      : .onSiteProcessIntroduction(documentSelection)
  }

  // MARK: Private

  private let documentSelection: DocumentSelection

  @ObservationIgnored @Injected(\.eidRequestContext) private var context
}

// MARK: - DocumentSelection + chipImage

extension DocumentSelection {

  var chipImage: ImageAsset {
    switch self {
    case .identityCard,
         .passport:
      Assets.idcardChip
    case .euEftaResidentPermit,
         .legitimationCard,
         .nonEuEftaResidentPermit:
      Assets.foreignerCardChip
    }
  }
}
