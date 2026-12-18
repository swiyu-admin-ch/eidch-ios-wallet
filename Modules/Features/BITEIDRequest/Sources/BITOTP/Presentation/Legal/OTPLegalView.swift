import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

struct OTPLegalView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.legal.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestOtpLegalTitle)
      InformationBody(L10n.tkEidRequestOtpLegalBody)
      InformationLink(L10n.tkEidRequestOtpLegalTermsLinkText) {
        openLink(L10n.tkEidRequestOtpLegalTermsLinkValue)
      }
      InformationLink(L10n.tkEidRequestOtpLegalPrivacyLinkText) {
        openLink(L10n.tkEidRequestOtpLegalPrivacyLinkValue)
      }
    } actions: {
      InformationButton(L10n.tkEidRequestOtpLegalPrimaryButton) {
        navigator.navigate(to: OTPDestinations.email)
      }
      InformationButton(L10n.tkEidRequestOtpLegalSecondaryButton, identifier: InformationButton.secondaryButton) {
        navigator.dismiss()
      }
      .buttonStyle(.secondary)
    }
    .closeButtonToolbar { navigator.dismiss() }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @Environment(\.openURL) private var openURL

  private func openLink(_ link: String) {
    guard let url = URL(string: link) else { return }
    openURL(url)
  }
}

#Preview {
  OTPLegalView()
}
