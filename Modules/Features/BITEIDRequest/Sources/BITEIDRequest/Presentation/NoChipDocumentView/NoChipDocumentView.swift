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
    InformationView {
      InformationHero(image: Assets.noChipPassport.swiftUIImage)
    } content: {
      InformationTitle(L10n.eidRequestNoChipDocumentTitle)
      InformationBody(content)
    } actions: {
      InformationButton(primaryButton) {
        if identityType == .identityCard {
          navigator.returnToCheckpoint(EIDRequestCheckpoints.scanDocumentInformation)
        } else {
          openOnsiteRequest()
        }
      }
      InformationButton(secondaryButton, identifier: InformationButton.secondaryButton) {
        if identityType == .identityCard {
          openOnsiteRequest()
        } else {
          navigator.dismiss()
        }
      }
      .buttonStyle(.secondary)
    }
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
      return L10n.eidRequestOnSiteSkipButton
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
    guard let url = URL(string: L10n.eidRequestOnSiteRequestLinkValue) else { return }
    openURL(url)
  }
}

#Preview {
  NoChipDocumentView(identityType: .foreignerPermit)
}
