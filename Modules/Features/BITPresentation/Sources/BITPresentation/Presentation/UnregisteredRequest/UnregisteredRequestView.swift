import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - UnregisteredRequestView

struct UnregisteredRequestView: View {

  // MARK: Lifecycle

  init(context: AuthorizationRequestContext) {
    _viewModel = State(wrappedValue: Container.shared.unregisteredRequestViewModel(context))
  }

  // MARK: Internal

  var body: some View {
    InformationView {
      InformationHero(image: Assets.warningShield.swiftUIImage)
    } content: {
      InformationTitle(L10n.tkPresentUnregisteredRequestTitle)
      InformationBody(L10n.tkPresentUnregisteredRequestBody)
    } actions: {
      InformationButton(L10n.tkPresentUnregisteredRequestPrimaryButton, identifier: InformationButton.secondaryButton) {
        viewModel.proceed()
      }
      .buttonStyle(.secondary)
      Button {
        viewModel.cancel(navigator)
      } label: {
        Text(L10n.tkGlobalCancel)
          .padding(.vertical, .x3)
          .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
      }
      .buttonStyle(.borderless)
    }
    .navigationBarBackButtonHidden()
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
  @State private var viewModel: UnregisteredRequestViewModel
}

#if DEBUG
#Preview {
  UnregisteredRequestView(context: .Mock.vcSdJwtSample)
}
#endif
