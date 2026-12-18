import BITCore
import BITL10n
import BITTheming
import FactoryKit
import Foundation

@MainActor
@Observable
class BackupCreationViewModel: ViewModel {

  // MARK: Lifecycle

  init(recoveryKey: String) {
    self.recoveryKey = recoveryKey
  }

  // MARK: Internal

  enum State: Equatable {
    case loading
    case result(URL)
    case error(ErrorDataset)
  }

  override var errorPrefix: String {
    "BA"
  }

  var state = State.loading
  var shouldReturnToBackup = false

  func onAppear() async {
    do {
      let url = try await createBackupUseCase(recoveryKey: recoveryKey)
      state = .result(url)
    } catch {
      state = .error(.backupCreation(log(error)))
    }
  }

  func finish() {
    guard case .result(let url) = state else { return }
    deleteBackupUseCase(url)
    shouldReturnToBackup = true
  }

  // MARK: Private

  private let recoveryKey: String

  @ObservationIgnored @Injected(\.createBackupUseCase) private var createBackupUseCase
  @ObservationIgnored @Injected(\.deleteBackupUseCase) private var deleteBackupUseCase
}
