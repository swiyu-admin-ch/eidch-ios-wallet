import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - MetadataCredentialGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol MetadataCredentialGeneratorProtocol: Sendable {
  func generate(for credentialsWithKeyBinding: [CredentialWithKeyBinding], selectedCredential: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported, context: CredentialGeneratorContext) throws -> VerifiableCredential
  func generateDeferred(
    _ deferredCredentialContext: DeferredCredentialContext,
    keyBindings: [KeyBinding],
    selectedCredential: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported,
    context: CredentialGeneratorContext) throws
    -> DeferredCredential
}

// MARK: - MetadataCredentialGenerator

struct MetadataCredentialGenerator: MetadataCredentialGeneratorProtocol {

  // MARK: Internal

  func generate(for credentialsWithKeyBinding: [CredentialWithKeyBinding], selectedCredential: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported, context: CredentialGeneratorContext) throws -> VerifiableCredential {
    guard let primaryCredentialWithKeyBinding = credentialsWithKeyBinding.first else {
      throw MetadataCredentialGeneratorError.missingCredentialWithBinding
    }

    // For now we assume all credentials in the batch are equivalent and use the first.
    // Claim equality across credentials will be validated in a future iteration.
    let primaryCredential = primaryCredentialWithKeyBinding.credential
    let claimClusters = try metadataRenderer.clusters(for: primaryCredential.getClaimsJSON(.nonTechnical), configuration: selectedCredential)
    let credentialDisplays = metadataRenderer.displays(for: selectedCredential)

    let bundleItems = createBundleItems(from: credentialsWithKeyBinding)

    guard let firstBundleItem = bundleItems.first else {
      throw MetadataCredentialGeneratorError.noBundleItemGenerated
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
    selectedCredential: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported,
    context: CredentialGeneratorContext) throws
    -> DeferredCredential
  {
    let credentialDisplays = metadataRenderer.displays(for: selectedCredential)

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

  @Injected(\.metadataRenderer) private var metadataRenderer

  private func createBundleItems(from credentialsWithKeyBinding: [CredentialWithKeyBinding]) -> [BundleItem] {
    credentialsWithKeyBinding.map { credentialWithKeyBinding in
      let payload = Data(credentialWithKeyBinding.credential.raw.utf8)
      return BundleItem(payload: payload, status: .unknown, keyBinding: credentialWithKeyBinding.keyBinding)
    }
  }
}

// MARK: - MetadataCredentialGeneratorError

enum MetadataCredentialGeneratorError: String, AppError {
  case missingCredentialWithBinding = "CG000"
  case noBundleItemGenerated = "CG001"

  var failureReason: String? {
    switch self {
    case .missingCredentialWithBinding: "There is no bound credential available for generating credential"
    case .noBundleItemGenerated: "No bundle item got generated"
    }
  }
}
