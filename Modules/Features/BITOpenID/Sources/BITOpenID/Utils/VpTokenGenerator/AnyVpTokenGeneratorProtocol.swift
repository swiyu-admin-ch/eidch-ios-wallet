import BITAnyCredentialFormat
import BITClaimsPathPointer
import BITVault
import Foundation
import Spyable

public typealias VpToken = String

// MARK: - AnyVpTokenGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol AnyVpTokenGeneratorProtocol: Sendable {
  func generate(authorizationRequest: AuthorizationRequest, credential: any AnyCredential, keyPair: VaultKeyPair?, paths: [ClaimsPathPointer], withOrigin: String?) throws -> VpToken
}
