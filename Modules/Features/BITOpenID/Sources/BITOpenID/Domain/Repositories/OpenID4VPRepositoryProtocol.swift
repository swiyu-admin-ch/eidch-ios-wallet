import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol OpenID4VPRepositoryProtocol: Sendable {
  func fetch(from url: URL) async throws -> AuthorizationRequestJWS
  func submit(authorizationResponse: AuthorizationResponse, to url: URL, encryption: AuthorizationResponseEncryption) async throws -> PresentationResponse?
  func decline(url: URL, state: String?, with error: AuthorizationResponseErrorBody.Code) async throws -> PresentationResponse?
}
