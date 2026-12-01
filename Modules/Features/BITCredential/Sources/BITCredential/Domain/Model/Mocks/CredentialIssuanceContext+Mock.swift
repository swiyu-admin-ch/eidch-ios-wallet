#if DEBUG
import BITNonCompliance
@testable import BITOpenID

extension CredentialIssuanceContext {
  enum Mock {
    static let sample = create()

    static func create(issuerDid: String = "did:example:issuer", vcSchemaId: String = "vct") -> CredentialIssuanceContext {
      CredentialIssuanceContext(
        offer: CredentialOffer.Mock.sample,
        metadataWrapper: CredentialIssuerMetadataWrapper.Mock.sample)
    }

    static func sample(requiredTransactionCode: TransactionCode) -> CredentialIssuanceContext {
      let offer = CredentialOffer.Mock.sample
      return CredentialIssuanceContext(
        offer: CredentialOffer(
          issuer: offer.issuer,
          grants: Grants(urn: Urn(preAuthorizedCode: offer.preAuthorizedCode, transactionCode: requiredTransactionCode)),
          credentialConfigurationIds: offer.credentialConfigurationIds),
        metadataWrapper: sample.metadataWrapper)
    }
  }
}

#endif
