import BITEntities
import Foundation

extension CredentialEntity {

  var issuerUrlWithFallback: URL? {
    URL(string: issuerUrl) ?? URL(string: "file://") // Fallback url is a hotfix (1.17.1) for pre-metadata enforcement of the issuerUrl in a credential metadata
  }
}
