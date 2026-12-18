import BITL10n
import BITNavigation
import BITPresentation
import BITTheming
import FactoryKit
import SwiftUI

struct LegalRepresentantVerificationView: View {

  // MARK: Lifecycle

  init(caseId: String) {
    _viewModel = StateObject(wrappedValue: Container.shared.legalRepresentantVerificationViewModel(caseId))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.idCheck.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkEidRequestGuardianVerificationPrimary)
      InformationBody(L10n.tkEidRequestGuardianVerificationSecondary)
      InformationCaption(L10n.tkEidRequestGuardianVerificationTertiary)
    } actions: {
      InformationButton(L10n.tkEidRequestGuardianVerificationButtonStart) {
        await viewModel.startVerification()
      }
    }
    .toolbar(.visible)
    .navigate(to: $viewModel.destination)
    .navigationDismiss(trigger: $viewModel.isNavigationCloseTriggered)
    .navigationCheckpoint(PresentationCheckpoints.didFinish) { state in
      Task {
        await viewModel.finish(with: state)
      }
    }
  }

  // MARK: Private

  @StateObject private var viewModel: LegalRepresentantVerificationViewModel
}

#Preview {
  LegalRepresentantVerificationView(caseId: "caseId")
}
