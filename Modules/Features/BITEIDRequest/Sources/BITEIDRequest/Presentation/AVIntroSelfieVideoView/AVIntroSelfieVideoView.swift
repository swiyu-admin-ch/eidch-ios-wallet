import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

struct AVIntroSelfieVideoView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(lottie: Lotties.confirmIdentity)
    } content: {
      InformationTitle(L10n.tkEidRequestAutoVerificationIntroSelfieVideoPrimary)
      ScanInstructionsView(instructions)
    } actions: {
      InformationButton(L10n.tkGlobalContinue) {
        navigator.navigate(to: EIDRequestDestinations.recordSelfie)
      }
    }
    .navigationBarBackButtonHidden()
    .defaultEidRequestToolbar()
    .navigationCheckpoint(EIDRequestCheckpoints.recordSelfieInformation)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  private let instructions = [
    L10n.tkEidRequestAutoVerificationIntroSelfieVideoBackgroundBody,
    L10n.tkEidRequestAutoVerificationIntroSelfieVideoRecordBody,
    L10n.tkEidRequestAutoVerificationIntroSelfieVideoMoveHeadBody,
    L10n.tkEidRequestAutoVerificationIntroSelfieVideoLightingBody,
  ]

}

#Preview {
  AVIntroSelfieVideoView()
}
