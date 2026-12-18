import BITAVWrapper
import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - ScanDocumentView

struct ScanDocumentView: View {

  // MARK: Internal

  var body: some View {
    GeometryReader { geo in
      scannerView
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
          let frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
          viewModel.scanFrame = frame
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
        .onChange(of: orientation, initial: true) {
          viewModel.uiOrientationDidChange(to: $1)
        }
    }
  }

  // MARK: Private

  @State private var size = CGSize.zero
  @State private var isCameraAuthorized = false

  @InjectedObservable(\.scanDocumentViewModel) private var viewModel: ScanDocumentViewModel

  @Orientation private var orientation

  private var imageOverlayOrientation: Double {
    if !orientation.isLandscape {
      return 90
    }

    return 0
  }

  private var isBackOverlayVisible: Bool {
    viewModel.scanningState == .verso
  }

  private var scannerView: some View {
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

      if !viewModel.isLoading {
        cameraOverlay
      }

      if orientation.isLandscape {
        recordingButtonView
          .frame(maxWidth: .infinity, alignment: .trailing)
          .padding(.trailing, .x10)
      }
    }
    .ignoresSafeArea(edges: orientation.isLandscape ? [.horizontal] : [])
    .safeAreaInset(edge: .bottom) {
      if !orientation.isLandscape {
        recordingButtonView
      }
    }
    .popup(isPresented: $viewModel.isNotificationPresented, view: {
      popupView(viewModel.notification)
    }) {
      $0.appearFrom(.topSlide)
        .position(.top)
        .closeOnTap(false)
        .closeOnTapOutside(false)
        .type(.floater(verticalPadding: .x8, horizontalPadding: .x4, useSafeAreaInset: true))
    }
  }

  private var recordingButtonView: some View {
    RecordingButton(state: $viewModel.buttonState, onTapInitial: viewModel.startScan, onTapRecord: viewModel.stopScan)
      .accessibilityLabel(viewModel.buttonStateAccessibilityLabel)
      .accessibilitySortPriority(AccessibilityPriority.x3.rawValue)
  }

  private var cameraOverlay: some View {
    ZStack {
      viewModel.overlayImage.front
        .resizable()
        .aspectRatio(contentMode: .fit)
        .padding(.x4)
        .rotationEffect(.degrees(imageOverlayOrientation))
        .opacity(isBackOverlayVisible ? 0 : 1)
        .accessibilityRemoveTraits(.isImage)
        .accessibilityLabel(L10n.tkEidRequestScanDocumentOverlayFrontAlt)

      viewModel.overlayImage.back
        .resizable()
        .aspectRatio(contentMode: .fit)
        .padding(.x4)
        .rotationEffect(.degrees(imageOverlayOrientation))
        .opacity(isBackOverlayVisible ? 1 : 0)
        .accessibilityRemoveTraits(.isImage)
        .accessibilityLabel(L10n.tkEidRequestScanDocumentOverlayBackAlt)
    }
    .accessibilitySortPriority(AccessibilityPriority.x2.rawValue)
  }
}

extension ScanDocumentView {
  private var navigationTitle: Text {
    Text(viewModel.title)
      .accessibilityLabel("\(viewModel.title). \(L10n.eidRequestCameraOnAlt)")
  }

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

#if DEBUG
#Preview {
  ScanDocumentView()
}
#endif
