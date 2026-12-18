import BITCredentialShared
import BITEntities

extension CredentialAuthenticationEntity {
  convenience init(_ authentication: CredentialAuthentication) throws {
    self.init()
    accessToken = authentication.accessToken
    tokenType = authentication.tokenType.rawValue
    refreshToken = authentication.refreshToken
    dpopKeyBinding = try authentication.dpopBinding.map { try KeyBindingEntity($0) }
  }
}
