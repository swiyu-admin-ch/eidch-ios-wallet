import BITCore
import BITL10n
import FactoryKit
import Foundation

@MainActor
@Observable
class BackupRecoveryKeyConfirmationViewModel: ViewModel {

  // MARK: Internal

  var errorMessage: String?
  var isConfirmed = false

  var recoveryKeyInput = "" {
    didSet { errorMessage = nil }
  }

  var isSubmitEnabled: Bool {
    !recoveryKeyInput.isEmpty
  }

  func onAppear() async {
    guard recoveryKey == nil else { return }

    do {
      recoveryKey = try await getRecoveryKeyUseCase()
    } catch {
      let event = log(error)
      errorMessage = L10n.tkErrorGenericPrimaryWithCode(event.displayCode)
    }
  }

  func submit() {
    guard isSubmitEnabled else { return }

    guard recoveryKeyInput == recoveryKey else {
      errorMessage = L10n.tkBackupConfirmRecoveryKeyInputError(BackupError.recoveryKeyMismatch.code)
      return
    }

    isConfirmed = true
  }

  // MARK: Private

  private var recoveryKey: String?

  @ObservationIgnored @Injected(\.getRecoveryKeyUseCase) private var getRecoveryKeyUseCase
}
