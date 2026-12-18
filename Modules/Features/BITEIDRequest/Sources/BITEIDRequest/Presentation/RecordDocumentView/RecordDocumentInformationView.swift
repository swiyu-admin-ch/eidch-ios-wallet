import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

struct RecordDocumentInformationView: View {

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(lottie: lottieView)
    } content: {
      InformationTitle(L10n.tkEidRequestRecordDocumentInformationPrimary)
      ScanInstructionsView(instructions)
    } actions: {
      InformationButton(L10n.tkEidRequestRecordDocumentInformationButtonPrimary) {
        navigator.navigate(to: EIDRequestDestinations.recordDocument)
      }
    }
    .navigationDestination(EIDRequestDestinations.self)
    .navigationBarTitleDisplayMode(.inline)
    .defaultEidRequestToolbar()
    .navigationCheckpoint(EIDRequestCheckpoints.recordDocumentInformation)
    .navigationBarBackButtonHidden()
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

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
