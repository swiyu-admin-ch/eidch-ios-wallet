import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct OTPIntroView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.eid.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestOtpIntroTitle)
      InformationBody(L10n.tkEidRequestOtpIntroBody)
    } actions: {
      InformationButton(L10n.tkEidRequestOtpIntroPrimaryButton) {
        navigator.navigate(to: OTPDestinations.legal)
      }
      InformationButton(L10n.tkEidRequestOtpIntroSecondaryButton, identifier: InformationButton.secondaryButton) {
        navigator.dismiss()
      }
      .buttonStyle(.secondary)
      if isOTPSkipEnabled {
        InformationButton(L10n.tkEidRequestOtpEmailSkipButton, identifier: "skipButton") {
          navigator.navigate(to: OTPDestinations.external(.eidRequest))
        }
        .buttonStyle(.secondary)
      }
    }
    .navigationBarBackButtonHidden()
    .closeButtonToolbar { navigator.dismiss() }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @Injected(\.isOTPSkipEnabled) private var isOTPSkipEnabled
}

#Preview {
  OTPIntroView()
}
