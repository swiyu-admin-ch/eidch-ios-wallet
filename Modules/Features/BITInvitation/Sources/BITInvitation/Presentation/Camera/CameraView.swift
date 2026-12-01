import BITL10n
import BITNavigation
import BITQRCode
import BITTheming
import FactoryKit
import PopupView
import SwiftUI

// MARK: - CameraView

struct CameraView: View {

  // MARK: Internal

  var body: some View {
    GeometryReader { geo in
      content
        .cameraPermission { state in
          Task {
            await viewModel.onCameraPermissionChange(state)
          }
        }
        .popup(isPresented: $viewModel.isTorchEnabled) {
          torchTipView
        } customize: {
          $0.type(.floater())
            .closeOnTap(false)
            .appearFrom(.bottomSlide)
            .dismissCallback {
              focus = .flashlight
            }
        }
        .popup(item: $viewModel.notificationState, itemView: notificationView, customize: customizeNotification)
        .onChange(of: viewModel.notificationState, focusOnNotificationIfNeeded)
        .popup(isPresented: .constant(viewModel.isLoading)) {
          progressView
        } customize: {
          $0.type(.floater())
            .closeOnTap(false)
            .appearFrom(.centerScale)
            .position(.bottom)
        }
        .navigate(to: $viewModel.destination)
        .navigationCheckpoint(InvitationCheckpoints.scanner)
        .task { await viewModel.onAppear() }
        .onDisappear { viewModel.stopScanning() }
        .navigationBarBackButtonHidden()
        .navigationTitle(L10n.tkQrscannerScanningTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
        .transparentToolbarBackground(isActive: true, topInset: geo.safeAreaInsets.top)
        .accessibilityElement(children: .contain)
    }
  }

  // MARK: Private

  private enum FocusableElement {
    case tip, flashlight
  }

  @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled
  @Environment(\.invitationTabBarInset) private var bottomInset

  @AccessibilityFocusState private var focus: FocusableElement?

  private let tipViewMaxWidth: CGFloat = 350

  @Orientation private var orientation
  @InjectedObservable(\.cameraViewModel) private var viewModel

  private var content: some View {
    scannerView
      .ignoresSafeArea(edges: orientation.isLandscape ? [.horizontal] : [])
  }

  private func focusOnNotificationIfNeeded(oldValue: CameraViewModel.NotificationState?, newState: CameraViewModel.NotificationState?) {
    Task { @MainActor in
      try await Task.sleep(seconds: 0.3)
      guard !Task.isCancelled else { return }
      focus = newState == nil ? nil : .tip

      guard voiceOverEnabled, newState == nil else { return }
      UIAccessibility.post(notification: .screenChanged, argument: nil)
    }
  }
}

// MARK: - Components

extension CameraView {
  @ToolbarContentBuilder
  private var toolbarContent: some ToolbarContent {
    ToolbarItem(placement: .topBarTrailing) {
      Button(action: { viewModel.toggleTorch() }, label: {
        Image(systemName: viewModel.isTorchEnabled ? "flashlight.on.fill" : "flashlight.off.fill")
      })
      .contentShape(.accessibility, Circle().inset(by: .x1))
      .accessibilityLabel(viewModel.isTorchEnabled ? L10n.tkQrscannerLightonLabel : L10n.tkQrscannerLightoffLabel)
      .accessibilityFocused($focus, equals: .flashlight)
    }
  }

  private var scannerView: some View {
    CameraPreview(
      session: viewModel.cameraManager.session,
      object: viewModel.cameraManager.capturedObject,
      centerFocusAreaOnLeftHalfInLandscape: true,
      viewModel.didMoveFocusArea(to:))
      .ignoresSafeArea()
      .accessibilityHidden(true)
  }

  private var progressView: some View {
    ProgressViewLabelBadge(
      text: L10n.tkGlobalPleasewait,
      background: ThemingAssets.Background.tertiary.swiftUIColor,
      foreground: ThemingAssets.Label.primary.swiftUIColor)
      .accessibilityHidden(true)
      .padding(.bottom, bottomInset)
  }

  private var torchTipView: some View {
    LabelBadge(text: L10n.tkQrscannerLightonTitle, backgroundColor: ThemingAssets.Brand.Bright.navyBlue.swiftUIColor, image: "sun.min")
      .padding(.bottom, bottomInset)
  }

}

// MARK: - Notification Popups

extension CameraView {
  private var helpTipView: some View {
    tipView(
      primary: L10n.tkQrscannerScanningTitle,
      secondary: L10n.tkQrscannerScanningBody,
      icon: Assets.qrcode.swiftUIImage,
      close: viewModel.closeTipView)
      .frame(maxWidth: orientation.isPortrait ? .infinity : tipViewMaxWidth)
      .padding(.horizontal, orientation.isPortrait ? .x3 : .x1)
  }

  @ViewBuilder
  private func notificationView(_ notification: CameraViewModel.NotificationState) -> some View {
    if orientation.isPortrait {
      notificationContent(notification)
    } else {
      HStack {
        Spacer()
        notificationContent(notification)
      }
    }
  }

  @ViewBuilder
  private func notificationContent(_ notification: CameraViewModel.NotificationState) -> some View {
    switch notification {
    case .tip: helpTipView
    case .failure(let error): errorView(error)
    }
  }

  private func errorView(_ error: Error) -> some View {
    let invitationError = error as? InvitationError ?? .invalidQRCode()
    return tipView(
      primary: invitationError.primaryText,
      secondary: [invitationError.secondaryText, viewModel.errorCode].compactMap { $0 }.joined(separator: " "),
      icon: invitationError.icon,
      close: viewModel.startScanning)
      .frame(maxWidth: orientation.isPortrait ? .infinity : tipViewMaxWidth)
      .padding(.horizontal, orientation.isPortrait ? .x3 : .x1)
  }

  private func tipView(
    primary: String?,
    secondary: String?,
    icon: Image?,
    close: @escaping () -> Void)
    -> some View
  {
    Notification(
      image: icon,
      imageColor: ThemingAssets.Label.primary.swiftUIColor,
      title: primary,
      titleColor: ThemingAssets.Label.primary.swiftUIColor,
      content: secondary ?? String(),
      contentColor: ThemingAssets.Label.secondary.swiftUIColor,
      closeAction: close,
      background: ThemingAssets.Background.tertiary.swiftUIColor,
      closeButtonStyle: .secondary)
      .accessibilityFocused($focus, equals: .tip)
      .padding(.bottom, bottomInset)
  }

  private func customizeNotification<PopupContent: View>(_ parameters: Popup<PopupContent>.PopupParameters) -> Popup<PopupContent>.PopupParameters {
    switch viewModel.notificationState {
    case .none:
      parameters

    case .tip:
      parameters
        .type(.floater())
        .appearFrom(.bottomSlide)

    case .failure:
      parameters
        .type(.floater())
        .appearFrom(.bottomSlide)
        .autohideIn(voiceOverEnabled ? nil : 7)
    }
  }

}
