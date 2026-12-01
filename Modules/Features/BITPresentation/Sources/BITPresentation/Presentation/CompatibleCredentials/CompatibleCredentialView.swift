import BITCredential
import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - CompatibleCredentialView

struct CompatibleCredentialView: View {

  // MARK: Lifecycle

  init(context: AuthorizationRequestContext) {
    _viewModel = State(wrappedValue: Container.shared.compatibleCredentialViewModel(context))
  }

  // MARK: Internal

  @State var viewModel: CompatibleCredentialViewModel

  var body: some View {
    VStack(spacing: 0) {
      ActorHeaderView(verifier: viewModel.verifierDisplay, topInset: topInset) { actorInformation in
        navigator.navigate(to: PresentationDestinations.actorInformation(actorInformation))
      }

      List {
        credentialListSection
      }
      .listSectionSpacing(.x4)
      .contentMargins(.top, .x3, for: .scrollContent)
      .scrollContentBackground(.hidden)
    }
    .background(ThemingAssets.Background.secondary.swiftUIColor)
    .navigationBarHidden(true)
    .ignoresSafeArea(edges: .top)
    .safeAreaInset(edge: .bottom) {
      footer
    }
    .navigate(to: $viewModel.destination)
    .onColorSchemeChange { scheme in
      viewModel.updateCredentialViewModels(with: scheme.rawValue)
    }
    .readSafeAreaInsets(onChange: { insets in
      topInset = insets.top
    })
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @Environment(\.sizeCategory) private var sizeCategory

  @State private var topInset: CGFloat = 0

  private var credentialListSection: some View {
    SectionView(title: L10n.tkPresentCompatibleCredentialsPrimary) {
      CompatibleCredentialListView(viewModels: viewModel.credentialViewModels) { credentialViewModel in
        viewModel.didSelect(credential: credentialViewModel.credential)
      }
    }
    .groupedRowBackground()
  }

  private var footer: some View {
    ButtonSheet(colorConfig: .secondary) {
      Button(action: {
        navigator.returnToHomeSafely()
      }) {
        Label(L10n.tkGlobalCancel, systemImage: "xmark")
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.primary)
      .controlSize(.large)
    }
  }
}

#if DEBUG
#Preview {
  CompatibleCredentialView(context: .Mock.vcSdJwtSample)
}
#endif
