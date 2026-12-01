import BITL10n
import BITNavigation
import BITQRCode
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - ProximityEngagementView

struct ProximityEngagementView: View {

  // MARK: Lifecycle

  init() {
    _viewModel = State(wrappedValue: Container.shared.proximityEngagementViewModel())
  }

  // MARK: Internal

  var body: some View {
    Content(
      state: viewModel.state,
      closeAction: { navigator.returnToHomeSafely() },
      closeErrorViewAction: viewModel.closeErrorView)
      .navigate(to: $viewModel.destination)
      .bluetoothPermission { state in
        if state == .authorized {
          viewModel.start()
        }
      }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @State private var viewModel: ProximityEngagementViewModel
}

// MARK: ProximityEngagementView.Content

extension ProximityEngagementView {
  fileprivate struct Content: View {

    // MARK: Lifecycle

    init(
      state: ProximityEngagementViewModel.State,
      closeAction: @escaping () -> Void = {},
      closeErrorViewAction: @escaping () -> Void = {})
    {
      self.state = state
      self.closeAction = closeAction
      self.closeErrorViewAction = closeErrorViewAction
    }

    // MARK: Internal

    let tipViewMaxWidth: CGFloat = 350

    var body: some View {
      AdaptiveColumnsView(
        primaryContent: qrCodeCard,
        secondaryContent: qrText)
        .onAppear {
          UIAccessibility.post(notification: .screenChanged, argument: L10n.tkProximityEngagementTitle)
        }
        .background {
          ThemingAssets.Background.secondary.swiftUIColor
            .ignoresSafeArea()
        }
        .popup(isPresented: isErrorPopupPresented) {
          if case .error(let error, let errorCode) = state {
            if orientation.isPortrait {
              errorView(error, errorCode: errorCode)
            } else {
              HStack {
                Spacer()
                errorView(error, errorCode: errorCode)
              }
            }
          }
        } customize: {
          $0.type(.floater())
            .appearFrom(.bottomSlide)
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .navigationTitle(L10n.tkProximityEngagementTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Private

    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
    @Environment(\.invitationTabBarInset) private var bottomInset

    @Orientation private var orientation

    private let state: ProximityEngagementViewModel.State
    private let closeAction: () -> Void
    private let closeErrorViewAction: () -> Void

    private var isErrorPopupPresented: Binding<Bool> {
      Binding(
        get: {
          if case .error = state {
            return true
          }
          return false
        },
        set: { _ in })
    }

    private func qrText() -> some View {
      Text(L10n.tkProximityEngagementPrimary)
        .font(.custom.footnote)
        .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
        .multilineTextAlignment(.center)
        .padding(.horizontal, .x8)
    }

    private func qrCodeCard() -> some View {
      Card(background: .color(ThemingAssets.Brand.Core.white.swiftUIColor)) {
        ZStack {
          switch state {
          case .qrCode(let qrCode):
            EdrQRCodeView(content: qrCode, correctionLevel: .medium)
              .aspectRatio(1, contentMode: .fit)
              .accessibilityLabel(L10n.tkProximityEngagementQrCodeAltText)
          case .error,
               .loading:
            progressView()
          }
        }
      }
      .padding(.horizontal, .x4)
      .accessibilityElement(children: .combine)
    }

    private func progressView() -> some View {
      ProgressViewLabelBadge(
        text: L10n.tkGlobalPleasewait,
        background: ThemingAssets.Background.tertiary.swiftUIColor,
        foreground: ThemingAssets.Label.primary.swiftUIColor,
        accessibilityLabel: L10n.tkQrscannerProcessingAlt)
    }

    @ViewBuilder
    private func errorView(_ error: Error, errorCode: String) -> some View {
      let invitationError = error as? InvitationError ?? .invalidQRCode()
      Notification(
        image: invitationError.icon,
        imageColor: ThemingAssets.Label.primary.swiftUIColor,
        title: invitationError.primaryText,
        titleColor: ThemingAssets.Label.primary.swiftUIColor,
        content: (invitationError.secondaryText ?? "") + " (\(errorCode))",
        contentColor: ThemingAssets.Label.secondary.swiftUIColor,
        closeAction: closeErrorViewAction,
        background: ThemingAssets.Background.tertiary.swiftUIColor,
        closeButtonStyle: .secondary)
        .frame(maxWidth: orientation.isPortrait ? .infinity : tipViewMaxWidth)
        .padding(.horizontal, orientation.isPortrait ? .x3 : .x1)
        .padding(.bottom, bottomInset)
    }
  }
}

#if DEBUG
#Preview {
  NavigationStack {
    ProximityEngagementView.Content(state: .qrCode("https://swiyu"))
  }
}
#endif
