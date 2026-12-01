import BITActivity
import BITCredentialShared
import BITNonCompliance
import BITOpenID
import Foundation

extension Activity {
  init(context: AuthorizationRequestContext, credential: CompatibleCredential, type: ActivityType) {
    self.init(
      type: type,
      isCheckApp: context.isCheckApp,
      actorCompliance: context.actorCompliance.actorComplianceStatus,
      nonComplianceData: context.authorizationRequestJWS.rawJWS,
      nonComplianceReasonDisplays: context.actorCompliance.nonComplianceReasonDisplays,
      claims: credential.uniqueClaimPaths.map(ActivityClaim.init),
      actorDisplays: context.verifierDisplays.map(ActivityActorDisplay.init),
      bundleItem: credential.credential.presentableBundleItem.map(ActivityBundleItem.init))
  }
}

extension CompatibleCredential {
  fileprivate var uniqueClaimPaths: Set<String> {
    let allClaims = requestedClaimClusters.flatMap(\.allClaims)
    return Set(allClaims.map(\.path.stringValue))
  }
}

extension CredentialClaimCluster {
  fileprivate var allClaims: [CredentialClaim] {
    claims + childClusters.flatMap(\.allClaims)
  }
}

extension ActivityActorDisplay {
  fileprivate init(_ display: VerifierDisplay) {
    self.init(
      name: display.name,
      locale: display.locale,
      image: display.logo)
  }
}
