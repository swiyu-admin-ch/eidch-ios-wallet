import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

struct RecordDocumentInformationView: View {

  // MARK: Internal

  var body: some View {
    InformationView2(
      lottie: lottieView,
      contents: [
        .title(L10n.tkEidRequestRecordDocumentInformationPrimary, identifier: "primaryText"),
        .anyView { ScanInstructionsView(instructions) },
      ],
      actions: [
        .primary(L10n.tkEidRequestRecordDocumentInformationButtonPrimary, identifier: "primaryButton", { navigator in
          navigator.navigate(to: EIDRequestDestinations.recordDocument)
        }),
      ])
      .navigationDestination(EIDRequestDestinations.self)
      .navigationBarTitleDisplayMode(.inline)
      .defaultEidRequestToolbar()
      .navigationCheckpoint(EIDRequestCheckpoints.recordDocumentInformation)
      .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.eidRequestContext) private var context

  private let instructions = [
    L10n.tkEidRequestRecordDocumentInformationDocumentReadyBody,
    L10n.tkEidRequestRecordDocumentInformationDirectLightBody,
    L10n.tkEidRequestRecordDocumentInformationAlignFrameBody,
    L10n.tkEidRequestRecordDocumentInformationMoveTiltBody,
    L10n.tkEidRequestRecordDocumentInformationSecondPageBody,
    L10n.tkEidRequestRecordDocumentInformationRedButtonBody,
  ]

  private var lottieView: LottieView {
    guard case .passport = context.identityType else {
      return Lotties.recordDoc
    }
    return Lotties.recordPass
  }

}

#Preview {
  RecordDocumentInformationView()
}
