import BITAnalytics
import BITBackup
import BITCore
import FactoryKit
import Foundation

// MARK: - BackupViewModel

@MainActor
@Observable
final class BackupViewModel: ViewModel {

  // MARK: Internal

  override var errorPrefix: String {
    "BU"
  }

  var lastCreatedAt: Date?
  var isWalletEmpty = false

  func onAppear() async {
    do {
      lastCreatedAt = try await getLastBackupDateUseCase()
    } catch {
      lastCreatedAt = nil
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetLastBackupDate(error: error))
    }

    do {
      isWalletEmpty = try await !hasBackupCredentialsUseCase()
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotGetBackupCredentials(error: error))
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.getLastBackupDateUseCase) private var getLastBackupDateUseCase
  @ObservationIgnored @Injected(\.hasBackupCredentialsUseCase) private var hasBackupCredentialsUseCase
  @ObservationIgnored @Injected(\.analytics) private var analytics
}

// MARK: BackupViewModel.AnalyticsErrorEvent

extension BackupViewModel {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .couldNotGetBackupCredentials(let error),
           .couldNotGetLastBackupDate(let error):
        error
      }
    }

    case couldNotGetLastBackupDate(error: Error)
    case couldNotGetBackupCredentials(error: Error)
  }
}
