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
      cameraView
        .loadingOverlay(isPresented: viewModel.isLoading, message: L10n.tkLoaderInitializationPrimary)
        .disabled(viewModel.isLoading)
        .suspendInactivityTimeout()
        .onDisappear {
          viewModel.stop()
        }
        .cameraPermission { state in
          if state == .authorized {
            if isCameraAuthorized {
              viewModel.startCamera()
            }

            isCameraAuthorized = true
          }
        }
        .disablePhoneLock()
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .font(.custom.body)
        .defaultEidRequestToolbar()
        .navigationBarBackButtonHidden()
        .navigationTitle(L10n.tkEidRequestRecordSelfieTitle)
        .navigationBarTitleDisplayMode(.inline)
        .navigate(to: $viewModel.destination)
        .transparentToolbarBackground(isActive: true, topInset: geo.safeAreaInsets.top)
    }
  }

  // MARK: Private

  @State private var isCameraAuthorized = false

  @InjectedObservable(\.recordSelfieViewModel) private var viewModel: RecordSelfieViewModel

  @Orientation private var orientation
}

extension RecordSelfieView {
  private var cameraView: some View {
    ZStack(alignment: .center) {
      if isCameraAuthorized {
        GLViewWrapper(viewModel.avBeam.getGLView, orientation: orientation, viewDidLoad: viewModel.startCamera)
          .background(ThemingAssets.Background.secondary.swiftUIColor)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .ignoresSafeArea()
      } else {
        ThemingAssets.Background.secondary.swiftUIColor
          .ignoresSafeArea()
      }

      Assets.selfieOverlay.swiftUIImage
        .aspectRatio(contentMode: .fit)
        .padding(.x4)
        .accessibilityPriorityFocus()
        .accessibilityLabel("\(L10n.eidRequestCameraOnAlt). \(L10n.tkEidRequestRecordSelfiePictureFrameAlt)")
        .accessibilitySortPriority(AccessibilityPriority.x1.rawValue)
        .accessibilityRemoveTraits(.isImage)

      if orientation.isLandscape {
        HStack {
          Spacer()
          recordButtonView()
        }
      }
    }
    .ignoresSafeArea(edges: orientation.isLandscape ? [.horizontal] : [])
    .toast($viewModel.toast, position: .top, type: .info, announces: false)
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
