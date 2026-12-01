import BITL10n
import BITTheming
import SwiftUI

struct AVIntroSelfieVideoView: View {

  // MARK: Internal

  var body: some View {
    InformationView2(
      lottie: Lotties.confirmIdentity,
      contents: [
        .title(L10n.tkEidRequestAutoVerificationIntroSelfieVideoPrimary),
        .anyView { ScanInstructionsView(instructions) },
      ],
      actions: [
        .primary(L10n.tkGlobalContinue, { navigator in
          navigator.navigate(to: EIDRequestDestinations.recordSelfie)
        }),
      ])
      .navigationBarBackButtonHidden()
      .defaultEidRequestToolbar()
      .navigationCheckpoint(EIDRequestCheckpoints.recordSelfieInformation)
  }

  // MARK: Private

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
