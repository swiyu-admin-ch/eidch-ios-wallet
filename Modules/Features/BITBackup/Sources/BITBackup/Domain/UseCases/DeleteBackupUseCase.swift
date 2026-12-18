import BITAnalytics
import FactoryKit
import Foundation
import Spyable

// MARK: - DeleteBackupUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol DeleteBackupUseCaseProtocol: Sendable {
  func callAsFunction(_ url: URL)
}

// MARK: - DeleteBackupUseCase

struct DeleteBackupUseCase: DeleteBackupUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(_ url: URL) {
    do {
      try backupExportRepository.delete(at: url)
    } catch {
      analytics.log(event: AnalyticsEvent.backupDeletionFailed)
    }
  }

  // MARK: Private

  @Injected(\.backupExportRepository) private var backupExportRepository
  @Injected(\.analytics) private var analytics: AnalyticsProtocol
}

// MARK: DeleteBackupUseCase.AnalyticsEvent

extension DeleteBackupUseCase {
  enum AnalyticsEvent: AnalyticsEventProtocol {
    case backupDeletionFailed
  }
}
