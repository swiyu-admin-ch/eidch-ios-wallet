import BITAVWrapper
import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - RecordDocumentView

struct RecordDocumentView: View {

  // MARK: Internal

  var body: some View {
    GeometryReader { geo in
      cameraView
        .loadingOverlay(isPresented: viewModel.isLoading, message: L10n.tkLoaderInitializationPrimary)
        .disabled(viewModel.isLoading)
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
        .readSize { size in
          self.size = size
        }
        .suspendInactivityTimeout()
        .onDisappear {
          viewModel.stop()
        }
        .defaultEidRequestToolbar()
        .navigationBarBackButtonHidden()
        .navigationTitle(navigationTitle)
        .focusAccessibilityOnNavigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .navigate(to: $viewModel.destination)
        .transparentToolbarBackground(isActive: true, topInset: geo.safeAreaInsets.top)
    }
  }

  // MARK: Private

  @State private var size = CGSize.zero
  @State private var rotationAngle: Double = 0
  @State private var currentDisplayState = ScanningState.recto
  @State private var scale = 1.0
  @State private var isCameraAuthorized = false

  @InjectedObservable(\.recordDocumentViewModel) private var viewModel: RecordDocumentViewModel

  @Orientation private var orientation

  private let defaultScale = 1.0
  private let axis: (x: CGFloat, y: CGFloat, z: CGFloat) = (x: 0, y: 1, z: 0)
  private let animationDuration: TimeInterval = 0.4
  private let animatedScale: CGFloat = 0.95
  private let animatedRotationAngle: Double = 90
  private let oppositeRotationAngle: Double = 180
  private let rotationVisibilityRange: Range<Double> = 90..<270
  private let defaultRotationAngle: Double = 0
}

extension RecordDocumentView {
  private var navigationTitle: Text {
    Text(viewModel.title)
      .accessibilityLabel("\(viewModel.title). \(L10n.eidRequestCameraOnAlt)")
  }

  private var cameraView: some View {
    ZStack(alignment: .center) {
      if isCameraAuthorized {
        GLViewWrapper(viewModel.avBeam.getGLView, viewDidLoad: viewModel.startCamera)
          .background(ThemingAssets.Background.secondary.swiftUIColor)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .ignoresSafeArea()
      } else {
        ThemingAssets.Background.secondary.swiftUIColor
          .ignoresSafeArea()
      }

      ZStack {
        viewModel.overlayImage.front
          .resizable()
          .aspectRatio(contentMode: .fit)
          .padding(.x4)
          .scaleEffect(scale)
          .rotation3DEffect(
            .degrees(rotationAngle),
            axis: axis)
          .opacity(rotationVisibilityRange.contains(rotationAngle) ? 0 : 1)
          .accessibilityLabel(L10n.tkEidRequestRecordDocumentOverlayFrontAlt)
          .accessibilityRemoveTraits(.isImage)

        viewModel.overlayImage.back
          .resizable()
          .aspectRatio(contentMode: .fit)
          .padding(.x4)
          .scaleEffect(scale)
          .rotation3DEffect(
            .degrees(rotationAngle + oppositeRotationAngle),
            axis: axis)
          .opacity(rotationVisibilityRange.contains(rotationAngle) ? 1 : 0)
          .accessibilityLabel(L10n.tkEidRequestRecordDocumentOverlayBackAlt)
          .accessibilityRemoveTraits(.isImage)

        if orientation.isLandscape {
          recordButtonView()
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, .x4)
        }
      }
      .onChange(of: viewModel.scanningState) { _, newState in
        if newState != currentDisplayState {
          currentDisplayState = newState

          withAnimation(.easeInOut(duration: animationDuration * 2)) {
            rotationAngle = (newState == .verso) ? oppositeRotationAngle : defaultRotationAngle
            scale = animatedScale
          }

          DispatchQueue.main.asyncAfter(deadline: .now() + animationDuration) {
            withAnimation(.easeInOut(duration: animationDuration)) {
              scale = defaultScale
            }
          }
        }
      }
    }
    .ignoresSafeArea(edges: orientation.isLandscape ? [.horizontal] : [])
    .popup(isPresented: $viewModel.isNotificationPresented, view: {
      popupView(viewModel.notification)
    }) {
      $0.appearFrom(.topSlide)
        .position(.top)
        .closeOnTap(false)
        .closeOnTapOutside(false)
        .type(.floater(verticalPadding: .x8, horizontalPadding: .x4, useSafeAreaInset: true))
    }
    .safeAreaInset(edge: .bottom) {
      if !orientation.isLandscape {
        recordButtonView()
      }
    }
  }

  private func recordButtonView() -> some View {
    RecordingButton(state: $viewModel.recordingState, onTapInitial: viewModel.startRecordDocument, onTapRecord: viewModel.stopRecordDocument)
      .accessibilityLabel(viewModel.buttonStateAccessibilityLabel)
      .accessibilitySortPriority(AccessibilityPriority.x3.rawValue)
  }

}

extension RecordDocumentView {
  @ViewBuilder
  private func popupView(_ notification: AVBeamNotification?) -> some View {
    if let message = notification?.localizedDescription, !message.isEmpty {
      Text(message)
        .font(.custom.subheadline)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
        .padding(.horizontal, .x2)
        .padding(.vertical, .x1)
        .background(ThemingAssets.Background.tertiary.swiftUIColor)
        .clipShape(.capsule)
    }
  }
}

#Preview {
  RecordDocumentView()
}
