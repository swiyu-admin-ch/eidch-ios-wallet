import BITActivity
import BITCredentialShared
import BITNonCompliance

extension Activity {
  init(credential: VerifiableCredential, actorCompliance: ActorCompliance) {
    self.init(
      type: .issuance,
      isCheckApp: false,
      actorCompliance: actorCompliance.actorComplianceStatus,
      nonComplianceReasonDisplays: actorCompliance.nonComplianceReasonDisplays,
      actorDisplays: credential.issuerDisplays.map(ActivityActorDisplay.init),
      bundleItem: credential.presentableBundleItem.map(ActivityBundleItem.init))
  }
}

extension ActivityActorDisplay {
  init(display: CredentialIssuerDisplay) {
    self.init(
      name: display.name,
      locale: display.locale,
      image: display.image)
  }
}
