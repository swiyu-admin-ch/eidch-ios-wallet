import BITCredentialShared
import BITEntities
import Foundation

extension CredentialEntity {

  convenience init(_ credential: VerifiableCredential) throws {
    try self.init(base: credential)
    issuerDid = credential.issuer
    lastCredentialRequestAttemptAt = credential.lastRefreshAttemptAt
    refreshedAt = credential.refreshedAt
    try batches.append(BatchEntity(credential, createdAt: credential.createdAt))
  }

  convenience init(_ credential: DeferredCredential) throws {
    try self.init(base: credential)
    issuerDid = credential.issuerDid
    lastCredentialRequestAttemptAt = credential.polledAt
    try batches.append(BatchEntity(credential))
  }

  private convenience init(base credential: CredentialProtocol) throws {
    self.init()
    id = credential.id
    issuerUrl = credential.issuerUrl.absoluteString
    selectedConfigurationId = credential.selectedConfigurationId
    createdAt = credential.createdAt
    authentication = try CredentialAuthenticationEntity(credential.authentication)
  }
}
