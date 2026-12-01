import BITCredential
import BITL10n
import Foundation

extension ActorHeaderView {

  init(verifier: VerifierDisplay, topInset: CGFloat, onTapped: ((ActorInformation) -> Void)? = nil) {
    let name = verifier.name ?? L10n.tkPresentVerifierNameUnknown
    let identityTrust: IdentityTrust = verifier.isCheckApp ? .trustedCheckApp : .trusted
    self.init(
      name: name,
      identityTrust: identityTrust,
      actorCompliance: verifier.actorCompliance,
      imageData: verifier.logo,
      topInset: topInset,
      onTapped: onTapped)
  }

}
