import BITCredentialShared
import Foundation

struct CredentialGeneratorContext: Sendable {
  let credentialId: UUID
  let issuerUrl: URL
  let credentialConfigurationId: String
  let batchData: BatchData?
  let authentication: CredentialAuthentication
  let issuerDisplays: [CredentialIssuerDisplay]
  let medias: [CredentialMedia]
}
