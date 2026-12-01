import BITEIDRequestShared
import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

struct NoChipDocumentView: View {

  // MARK: Lifecycle

  init(identityType: IdentityType) {
    self.identityType = identityType
  }

  // MARK: Internal

  var body: some View {
    InformationView2(
      image: Assets.noChipPassport.swiftUIImage,
      contents: [
        .title(L10n.eidRequestNoChipDocumentTitle),
        .body(content),
      ],
      actions: [
        .primary(primaryButton) { navigator in
          if identityType == .identityCard {
            navigator.returnToCheckpoint(EIDRequestCheckpoints.scanDocumentInformation)
          } else {
            openOnsiteRequest()
          }
        },
        .secondary(secondaryButton) { _ in
          if identityType == .identityCard {
            openOnsiteRequest()
          } else {
            navigator.dismiss()
          }
        },
      ])
      .defaultEidRequestToolbar()
      .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @Environment(\.openURL) private var openURL
  @Environment(\.navigator) private var navigator

  private let identityType: IdentityType

  private var primaryButton: String {
    if identityType == .foreignerPermit {
      return L10n.eidRequestNoChipDocumentResidentPermitOnSiteButton
    }

    return L10n.eidRequestNoChipDocumentSwissIdUsePassportButton
  }

  private var secondaryButton: String {
    if identityType == .foreignerPermit {
      return L10n.eidRequestNoChipDocumentResidentPermitSkipButton
    }

    return L10n.eidRequestNoChipDocumentSwissIdOnSiteButton
  }

  private var content: String {
    if identityType == .foreignerPermit {
      return L10n.eidRequestNoChipDocumentResidentPermitBody
    }

    return L10n.eidRequestNoChipDocumentSwissIdBody
  }

  private func openOnsiteRequest() {
    guard let url = URL(string: L10n.eidRequestOnSiteProcessOnSiteRequestLinkValue) else { return }
    openURL(url)
  }
}

#Preview {
  NoChipDocumentView(identityType: .foreignerPermit)
}
