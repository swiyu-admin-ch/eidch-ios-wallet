import Foundation

// MARK: - DatabaseFeature

enum DatabaseFeature {
  case rawCredentialData
  case cluster
  case deferredCredential
  case none

  // MARK: Internal

  func getKeyBindingCount() -> Int {
    switch self {
    case .cluster,
         .deferredCredential,
         .rawCredentialData: 3
    case .none: 4
    }
  }

  func getDeferredCredentialCount() -> Int {
    switch self {
    case .cluster,
         .deferredCredential,
         .rawCredentialData: 0
    case .none: 1
    }
  }
}
