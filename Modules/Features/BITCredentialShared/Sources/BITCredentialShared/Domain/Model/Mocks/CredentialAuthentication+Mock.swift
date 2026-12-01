#if DEBUG
import Foundation
@testable import BITCore

extension CredentialAuthentication {
  struct Mock {
    static let sample = CredentialAuthentication(
      accessToken: "accessToken",
      refreshToken: "refreshToken")

    static let sampleWithoutRefreshToken = CredentialAuthentication(
      accessToken: "accessToken")
  }
}
#endif
