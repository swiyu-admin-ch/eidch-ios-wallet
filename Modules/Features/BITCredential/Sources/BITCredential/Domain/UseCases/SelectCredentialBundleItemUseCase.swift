import BITCore
import BITCredentialShared
import Spyable

// MARK: - SelectCredentialBundleItemUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol SelectCredentialBundleItemUseCaseProtocol: Sendable {
  func callAsFunction(_ credential: VerifiableCredential) throws -> BundleItem
}

// MARK: - SelectCredentialBundleItemUseCase

struct SelectCredentialBundleItemUseCase: SelectCredentialBundleItemUseCaseProtocol {

  func callAsFunction(_ credential: VerifiableCredential) throws -> BundleItem {
    guard let bundleItem = credential.presentableBundleItem else {
      throw SelectCredentialBundleItemUseCaseError.noBundleItem
    }
    return bundleItem
  }
}

// MARK: - SelectCredentialBundleItemUseCaseError

enum SelectCredentialBundleItemUseCaseError: String, AppError {
  case noBundleItem = "SC000"

  var failureReason: String? {
    switch self {
    case .noBundleItem: "No next presentable bundle item found"
    }
  }
}
