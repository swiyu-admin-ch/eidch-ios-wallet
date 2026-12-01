import BITCredential
import BITCredentialShared
import BITL10n
import BITNonCompliance
import Foundation

extension ActorHeaderView {

  init(
    issuer: CredentialIssuerDisplay?,
    actorCompliance: ActorCompliance,
    topInset: CGFloat,
    onTapped: ((ActorInformation) -> Void)? = nil)
  {
    let name = issuer?.name ?? L10n.tkErrorNotregisteredTitle
    self.init(
      name: name,
      identityTrust: .trusted,
      actorCompliance: actorCompliance,
      imageData: issuer?.image,
      topInset: topInset,
      onTapped: onTapped)
  }

  init(placeholderIssuer issuer: CredentialIssuerDisplay?, topInset: CGFloat) {
    self.init(
      viewModel: ActorHeaderViewModel(
        name: issuer?.name,
        identityTrust: .unknown,
        imageData: issuer?.image),
      topInset: topInset)
  }
}
