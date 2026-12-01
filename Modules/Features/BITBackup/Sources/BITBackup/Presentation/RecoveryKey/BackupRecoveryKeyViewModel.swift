import AuthenticationServices
import BITCore
import BITL10n
import BITTheming
import FactoryKit
import Foundation
import UIKit

// MARK: - BackupRecoveryKeyViewModel

@MainActor
@Observable
class BackupRecoveryKeyViewModel: ViewModel {

  // MARK: Lifecycle

  init(mode: Mode = .createBackup) {
    self.mode = mode
  }

  // MARK: Internal

  enum Mode {
    case createBackup
    case viewOnly
  }

  enum State: Equatable {
    case loading
    case result(String, hasBackup: Bool)
  }

  var state = State.loading
  var toast: Toast?
  var destination: BackupDestinations?
  var shouldReturnToBackup = false

  let mode: Mode

  var canRotateRecoveryKey: Bool {
    mode == .createBackup && hasBackup
  }

  func onAppear() async {
    guard recoveryKey == nil else { return }
    state = .loading
    toast = nil

    do {
      let lastCreatedAt = try await getLastBackupDateUseCase()
      state = try .result(await getRecoveryKeyUseCase(), hasBackup: lastCreatedAt != nil)
    } catch {
      _ = log(error)
    }
  }

  func copyRecoveryKey() {
    guard let recoveryKey else { return }

    pasteboard.setItems(
      [[UIPasteboard.typeAutomatic: recoveryKey]],
      options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(300)])
    toast = Toast(L10n.tkBackupRecoveryKeyCopied)
  }

  func confirmRecoveryKey() {
    switch mode {
    case .createBackup:
      guard recoveryKey != nil else { return }
      destination = .recoveryKeyConfirmation
    case .viewOnly:
      shouldReturnToBackup = true
    }
  }

  func saveRecoveryKey(using save: @MainActor (String) async throws -> Void) async {
    guard let recoveryKey else { return }

    do {
      try await save(recoveryKey)
    } catch {
      _ = log(error)
    }
  }

  func rotateRecoveryKey() async {
    guard mode == .createBackup else { return }

    do {
      state = try .result(await rotateRecoveryKeyUseCase(), hasBackup: true)
    } catch {
      _ = log(error)
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.getRecoveryKeyUseCase) private var getRecoveryKeyUseCase
  @ObservationIgnored @Injected(\.getLastBackupDateUseCase) private var getLastBackupDateUseCase
  @ObservationIgnored @Injected(\.rotateRecoveryKeyUseCase) private var rotateRecoveryKeyUseCase
  @ObservationIgnored @Injected(\.backupPasteboard) private var pasteboard

  private var recoveryKey: String? {
    if case .result(let key, _) = state { key } else { nil }
  }

  private var hasBackup: Bool {
    if case .result(_, let hasBackup) = state { hasBackup } else { false }
  }
}
