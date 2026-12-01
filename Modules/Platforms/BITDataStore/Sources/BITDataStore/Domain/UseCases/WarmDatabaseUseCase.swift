import FactoryKit
import Foundation
import Spyable

// MARK: - WarmDatabaseUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol WarmDatabaseUseCaseProtocol: Sendable {
  func callAsFunction() async
}

// MARK: - WarmDatabaseUseCase

struct WarmDatabaseUseCase: WarmDatabaseUseCaseProtocol {

  func callAsFunction() async {
    try? dataStore.warmDatabase()
  }

  // MARK: Private

  @Injected(\.dataStore) private var dataStore: RealmDataStoreProtocol
}
