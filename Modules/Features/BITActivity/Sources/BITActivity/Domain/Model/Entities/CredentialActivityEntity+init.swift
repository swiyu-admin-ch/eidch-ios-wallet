import BITEntities
import Foundation

extension CredentialActivityEntity {

  // MARK: Lifecycle

  public convenience init(_ activity: Activity) {
    self.init()
    id = activity.id
    setValues(from: activity)
    bundleItem = activity.bundleItem.map(ActivityBundleItemEntity.init)
    claims.append(objectsIn: activity.claims.map(ActivityClaimEntity.init))
    actorDisplays.append(objectsIn: activity.actorDisplays.map(ActivityActorDisplayEntity.init))
    nonComplianceReasonDisplays.append(objectsIn: (activity.nonComplianceReasonDisplays).map(NonComplianceReasonDisplayEntity.init))
  }

  // MARK: Public

  public func setValues(from activity: Activity) {
    type = activity.type.rawValue
    createdAt = activity.createdAt
    actorTrust = activity.isCheckApp ? ActorTrust.trustedCheckApp.rawValue : ActorTrust.trusted.rawValue
    vcSchemaTrust = VcSchemaTrust.trusted.rawValue
    actorCompliance = activity.actorCompliance.rawValue
    nonComplianceData = activity.nonComplianceData
  }
}
