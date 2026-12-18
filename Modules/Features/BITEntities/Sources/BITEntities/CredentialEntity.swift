import Foundation
import RealmSwift

public class CredentialEntity: Object {

  // MARK: Public

  @Persisted(primaryKey: true) public var id: UUID
  @Persisted public var issuerDid: String?
  @Persisted public var issuerUrl: String
  @Persisted public var selectedConfigurationId: String?
  @Persisted public var lastCredentialRequestAttemptAt: Date?
  @Persisted public var refreshedAt: Date?
  @Persisted public var createdAt = Date()

  @Persisted public var authentication: CredentialAuthenticationEntity?
  @Persisted public var batches = List<BatchEntity>()

  @Persisted public var activities = List<CredentialActivityEntity>()

  // MARK: Internal

  @Persisted var format: String
  @Persisted var credentialRendering: CredentialRenderingEntity?
  @Persisted var rawCredentialData: RawCredentialDataEntity?
  @Persisted var deferredCredential: DeferredCredentialEntity?
  @Persisted var verifiableCredential: VerifiableCredentialEntity?

}
