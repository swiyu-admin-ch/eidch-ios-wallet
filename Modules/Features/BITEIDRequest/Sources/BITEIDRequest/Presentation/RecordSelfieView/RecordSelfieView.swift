import BITAVWrapper
import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - RecordSelfieView

struct RecordSelfieView: View {

  // MARK: Internal

  var body: some View {
    GeometryReader { geo in
      content()
        .suspendInactivityTimeout()
        .onDisappear {
          viewModel.stop()
        }
        .cameraPermission { state in
          if state == .authorized {
            viewModel.checkInitializationState()
          }
        }
        .disablePhoneLock()
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .font(.custom.body)
        .animation(.easeInOut(duration: 0.4), value: viewModel.state)
        .defaultEidRequestToolbar()
        .navigationBarBackButtonHidden()
        .navigationTitle(viewModel.state == .camera ? L10n.tkEidRequestRecordSelfieTitle : "")
        .navigationBarTitleDisplayMode(.inline)
        .navigate(to: $viewModel.destination)
        .transparentToolbarBackground(isActive: true, topInset: geo.safeAreaInsets.top)
    }
  }

  func content() -> some View {
    ZStack {
      Color.clear
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedCorner(radius: .x6, corners: [.topLeft, .topRight]))
        .ignoresSafeArea(edges: .bottom)

      switch viewModel.state {
      case .loading:
        LoadingView(
          primary: L10n.tkLoaderInitializationPrimary,
          secondary: L10n.tkLoaderInitializationSecondary,
          action: LoadingView.Action(
            action: { viewModel.cancelInitialization(navigator) },
            buttonText: L10n.tkGlobalCancel))
          .transition(.opacity)
      case .camera:
        cameraView()
          .transition(.opacity)
      }
    }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @InjectedObservable(\.recordSelfieViewModel) private var viewModel: RecordSelfieViewModel

  @Orientation private var orientation
}

extension RecordSelfieView {
  private func cameraView() -> some View {
    ZStack(alignment: .center) {
      GLViewWrapper(viewModel.avBeam.getGLView, orientation: orientation)
        .background(ThemingAssets.Background.secondary.swiftUIColor)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()

      Assets.selfieOverlay.swiftUIImage
        .aspectRatio(contentMode: .fit)
        .padding(.x4)
        .accessibilityPriorityFocus()
        .accessibilityLabel("\(L10n.eidRequestCameraOnAlt). \(L10n.tkEidRequestRecordSelfiePictureFrameAlt)")
        .accessibilitySortPriority(AccessibilityPriority.x1.rawValue)

      if orientation.isLandscape {
        HStack {
          Spacer()
          recordButtonView()
        }
      }
    }
    .ignoresSafeArea(edges: orientation.isLandscape ? [.horizontal] : [])
    .toast($viewModel.toast, position: .top, type: .info)
    .safeAreaInset(edge: .bottom) {
      if !orientation.isLandscape {
        recordButtonView()
      }
    }
  }

  private func recordButtonView() -> some View {
    RecordingButton(state: $viewModel.recordingState, onTapInitial: viewModel.startRecordSelfie, onTapRecord: viewModel.stopRecordSelfie)
      .accessibilityLabel(viewModel.buttonStateAccessibilityLabel)
      .accessibilitySortPriority(AccessibilityPriority.x3.rawValue)
  }

}

#Preview {
  RecordSelfieView()
}
