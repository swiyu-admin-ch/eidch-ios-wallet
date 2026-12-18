import BITCredentialShared
import BITOpenID

extension CredentialAuthentication {
  init(_ authorization: IssuanceAuthorization, dpopBinding: KeyBinding?) {
    self.init(
      accessToken: authorization.accessToken.accessToken,
      tokenType: authorization.accessToken.tokenType,
      refreshToken: authorization.accessToken.refreshToken,
      dpopBinding: dpopBinding)
  }
}
