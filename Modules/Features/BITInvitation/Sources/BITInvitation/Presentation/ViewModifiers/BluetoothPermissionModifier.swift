import BITCore
import BITL10n
import BITTheming
import CoreBluetooth
import FactoryKit
import SwiftUI

// MARK: - BluetoothPermissionModifier

struct BluetoothPermissionModifier: ViewModifier {

  // MARK: Lifecycle

  init(
    isEnabled: Bool = true,
    onCancel: (() -> Void)? = nil,
    _ handler: ((BluetoothPermissionStatus) -> Void)? = nil)
  {
    self.isEnabled = isEnabled
    self.onCancel = onCancel
    self.handler = handler
  }

  // MARK: Internal

  func body(content: Content) -> some View {
    content
      .fullScreenCover(isPresented: $isPermissionPresented, onDismiss: onPermissionDismiss) {
        permissionView
          .transition(.push(from: .bottom))
      }
      .animation(.easeInOut, value: state)
      .onAppear {
        refreshPermissionStateIfNeeded(isEnabled: isEnabled)
      }
      .onChange(of: isEnabled) { _, isEnabled in
        if isEnabled {
          hasCancelledPermission = false
          refreshPermissionStateIfNeeded(isEnabled: isEnabled)
        } else {
          isPermissionPresented = false
        }
      }
      .onChange(of: state) { _, newState in
        guard !hasCancelledPermission else { return }
        isPermissionPresented = newState != .authorized
        handler?(newState)
      }
  }

  // MARK: Private

  @Environment(\.dismiss) private var dismiss
  @Environment(\.openURL) private var openURL

  @State private var isPermissionPresented = false
  @State private var hasCancelledPermission = false
  @State private var requestPermissionTask: Task<Void, Never>?
  @State private var state = BluetoothPermissionStatus.requestPermission

  @Injected(\.requestBluetoothPermissionUseCase) private var requestBluetoothPermissionUseCase: RequestBluetoothPermissionUseCaseProtocol

  private let isEnabled: Bool
  private let onCancel: (() -> Void)?
  private var handler: ((BluetoothPermissionStatus) -> Void)?

  @ViewBuilder
  private var permissionView: some View {
    switch state {
    case .requestPermission:
      notDeterminedView
    case .goToSettings:
      deniedView
    case .authorized:
      EmptyView()
    @unknown default:
      notDeterminedView
    }
  }

  private var deniedView: some View {
    NavigationStack {
      InformationView {
        InformationHero(image: Assets.bluetooth.swiftUIImage)
      } content: {
        InformationTitle(L10n.tkReceiveBluetoothPermissionPrimary)
        InformationBody(L10n.tkReceiveBluetoothPermissionSecondary)
      } actions: {
        InformationButton(state.label, alt: state.label, hint: state.labelHint) {
          openSettings()
        }
      }
      .closeButtonToolbar(cancelPermission)
    }
  }

  private var notDeterminedView: some View {
    NavigationStack {
      InformationView {
        InformationHero(image: Assets.bluetooth.swiftUIImage)
      } content: {
        InformationTitle(L10n.tkReceiveBluetoothPermissionPrimary)
        InformationBody(L10n.tkReceiveBluetoothPermissionSecondary)
      } actions: {
        InformationButton(state.label) {
          requestPermission()
        }
      }
      .closeButtonToolbar(cancelPermission)
    }
  }

  private func refreshPermissionStateIfNeeded(isEnabled: Bool) {
    guard isEnabled, !hasCancelledPermission else { return }
    state = CBManager.authorization.permissionStatus
    isPermissionPresented = state != .authorized
  }

  private func cancelPermission() {
    hasCancelledPermission = true
    requestPermissionTask?.cancel()
    requestPermissionTask = nil
    isPermissionPresented = false
  }

  private func onPermissionDismiss() {
    guard hasCancelledPermission else { return }

    if let onCancel {
      onCancel()
    } else {
      dismiss()
    }
  }

  private func requestPermission() {
    NotificationCenter.default.post(name: .permissionAlertPresented, object: nil)
    requestPermissionTask?.cancel()
    requestPermissionTask = Task {
      defer {
        NotificationCenter.default.post(name: .permissionAlertFinished, object: nil)
      }

      for await updatedStatus in requestBluetoothPermissionUseCase() {
        guard !Task.isCancelled else { return }
        state = updatedStatus
      }
    }
  }

  private func openSettings() {
    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
    openURL(url)
  }
}

// MARK: - View Extension

extension View {
  func bluetoothPermission(_ handler: ((BluetoothPermissionStatus) -> Void)? = nil) -> some View {
    modifier(BluetoothPermissionModifier(handler))
  }

  func bluetoothPermission(trigger: Bool, _ handler: ((BluetoothPermissionStatus) -> Void)? = nil) -> some View {
    modifier(BluetoothPermissionModifier(isEnabled: trigger, handler))
  }

  func bluetoothPermission(trigger: Bool = true, onCancel: @escaping () -> Void, _ handler: ((BluetoothPermissionStatus) -> Void)? = nil) -> some View {
    modifier(BluetoothPermissionModifier(isEnabled: trigger, onCancel: onCancel, handler))
  }
}
