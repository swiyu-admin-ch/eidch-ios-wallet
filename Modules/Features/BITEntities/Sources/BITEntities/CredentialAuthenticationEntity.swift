import Foundation
import RealmSwift

// MARK: - CredentialAuthenticationEntity

public class CredentialAuthenticationEntity: EmbeddedObject {

  // MARK: Public

  @Persisted public var tokenType: String
  @Persisted public var accessToken: String
  @Persisted public var refreshToken: String?
  @Persisted public var dpopKeyBinding: KeyBindingEntity?

  // MARK: Internal

  @Persisted var dpopBinding: DPoPBindingEntity?
}
