import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITOca
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - OcaCredentialGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol OcaCredentialGeneratorProtocol: Sendable {
  func generate(for credentialsWithKeyBinding: [CredentialWithKeyBinding], ocaBundle: OcaBundle, context: CredentialGeneratorContext) throws -> VerifiableCredential
  func generateDeferred(
    _ deferredCredentialContext: DeferredCredentialContext,
    keyBindings: [KeyBinding],
    ocaBundle: OcaBundle,
    context: CredentialGeneratorContext) throws
    -> DeferredCredential
}

// MARK: - OcaCredentialGenerator

struct OcaCredentialGenerator: OcaCredentialGeneratorProtocol {

  // MARK: Internal

  func generate(for credentialsWithKeyBinding: [CredentialWithKeyBinding], ocaBundle: OcaBundle, context: CredentialGeneratorContext) throws -> VerifiableCredential {
    guard let primaryCredentialWithKeyBinding = credentialsWithKeyBinding.first else {
      throw OcaCredentialGeneratorError.missingCredentialWithBinding
    }

    // For now we assume all credentials in the batch are equivalent and use the first.
    // Claim equality across credentials will be validated in a future iteration.
    let primaryCredential = primaryCredentialWithKeyBinding.credential
    let claimClusters = try ocaRenderer.clusters(for: primaryCredential.getClaimsJSON(.nonTechnical), format: primaryCredential.format, ocaBundle: ocaBundle)
    let credentialDisplays = ocaRenderer.displays(from: ocaBundle)

    let bundleItems = try createBundleItems(from: credentialsWithKeyBinding)

    guard let firstBundleItem = bundleItems.first else {
      throw OcaCredentialGeneratorError.noBundleItemGenerated
    }

    return VerifiableCredential(
      id: context.credentialId,
      progressionState: .unaccepted,
      bundleItems: bundleItems,
      nextPresentableBundleItemId: firstBundleItem.id,
      clusters: claimClusters,
      format: primaryCredential.format,
      issuerUrl: context.issuerUrl,
      selectedConfigurationId: context.credentialConfigurationId,
      issuer: primaryCredential.issuer,
      batchData: context.batchData,
      authentication: context.authentication,
      issuerDisplays: context.issuerDisplays,
      displays: credentialDisplays,
      validFrom: primaryCredential.validFrom,
      validUntil: primaryCredential.validUntil)
  }

  func generateDeferred(
    _ deferredCredentialContext: DeferredCredentialContext,
    keyBindings: [KeyBinding],
    ocaBundle: OcaBundle,
    context: CredentialGeneratorContext) throws
    -> DeferredCredential
  {
    let credentialDisplays = ocaRenderer.displays(from: ocaBundle)

    return DeferredCredential(
      transactionId: deferredCredentialContext.transactionId,
      format: deferredCredentialContext.format,
      issuerUrl: context.issuerUrl,
      selectedConfigurationId: context.credentialConfigurationId,
      issuerDisplays: context.issuerDisplays,
      displays: credentialDisplays,
      keyBindings: keyBindings,
      authentication: context.authentication)
  }

  // MARK: Private

  @Injected(\.ocaRenderer) private var ocaRenderer

  private func createBundleItems(from credentialsWithKeyBinding: [CredentialWithKeyBinding]) throws -> [BundleItem] {
    credentialsWithKeyBinding.map { credentialWithKeyBinding in
      let payload = Data(credentialWithKeyBinding.credential.raw.utf8)
      return BundleItem(payload: payload, status: .unknown, keyBinding: credentialWithKeyBinding.keyBinding)
    }
  }
}

// MARK: - OcaCredentialGeneratorError

enum OcaCredentialGeneratorError: String, AppError {
  case missingCredentialWithBinding = "OC000"
  case noBundleItemGenerated = "OC001"

  var failureReason: String? {
    switch self {
    case .missingCredentialWithBinding: "There is no bound credential available for generating credential"
    case .noBundleItemGenerated: "No bundle item got generated"
    }
  }
}
