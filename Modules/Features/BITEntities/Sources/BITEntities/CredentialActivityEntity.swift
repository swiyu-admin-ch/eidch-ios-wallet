import Foundation
import RealmSwift

public class CredentialActivityEntity: Object {

  // MARK: Public

  @Persisted(primaryKey: true) public var id: UUID
  @Persisted public var createdAt = Date()

  @Persisted public var type: String
  @Persisted public var actorTrust: String
  @Persisted public var vcSchemaTrust: String
  @Persisted public var actorCompliance: String
  @Persisted public var nonComplianceData: String?
  @Persisted public var issuer: String

  @Persisted public var bundleItem: ActivityBundleItemEntity?
  @Persisted public var media = List<MediaEntity>()
  @Persisted public var claims = List<ActivityClaimEntity>()
  @Persisted public var actorDisplays = List<ActivityActorDisplayEntity>()
  @Persisted public var nonComplianceReasonDisplays = List<NonComplianceReasonDisplayEntity>()

  @Persisted(originProperty: "activities")
  public var credential: LinkingObjects<CredentialEntity>

  // MARK: Internal

  @Persisted var credentialRendering: CredentialRenderingEntity?
  @Persisted var rawCredentialData: RawCredentialDataEntity?

}
