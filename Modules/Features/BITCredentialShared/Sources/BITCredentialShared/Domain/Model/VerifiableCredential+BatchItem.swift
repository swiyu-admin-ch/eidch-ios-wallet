import BITAnyCredentialFormat
import BITEntities
import Foundation

extension VerifiableCredential {

  public init(_ entity: CredentialEntity, batchItem: BatchItemEntity, status: CredentialStatus) throws {
    guard
      let batch = batchItem.batch.first,
      let issuer = entity.issuerDid,
      let issuerUrl = entity.issuerUrlWithFallback
    else {
      throw VerifiableCredentialError.invalidEntity
    }

    self.init(
      id: entity.id,
      createdAt: entity.createdAt,
      refreshedAt: entity.refreshedAt,
      progressionState: CredentialRules.progressionState(of: batch),
      bundleItems: [BundleItem(batchItem, status: status)],
      displayBundleItemId: batchItem.id,
      format: CredentialFormat(rawValue: batch.format.rawValue) ?? .vcSdJwt,
      issuerUrl: issuerUrl,
      selectedConfigurationId: entity.selectedConfigurationId,
      issuer: issuer,
      batchData: CredentialRules.batchData(of: batch),
      authentication: CredentialAuthentication(entity.authentication),
      validFrom: batch.validFrom,
      validUntil: batch.validUntil,
      media: batch.media.compactMap(CredentialMedia.init))
  }
}
