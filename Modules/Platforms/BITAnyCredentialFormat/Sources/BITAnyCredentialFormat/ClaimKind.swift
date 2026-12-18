import BITCore
import BITSdJWT

// MARK: - ClaimKind

public enum ClaimKind {
  case all
  case nonTechnical // claims that are credential format independent (e.g. without reserved claims for Sd-JWTs)
}

extension CredentialFormat {
  public func claims(_ claimKind: ClaimKind, in json: JSON) -> JSON {
    switch claimKind {
    case .all:
      json
    case .nonTechnical:
      json.filter { !VcSdJWSDecoder.nonSelectivelyDisclosableClaims.contains($0.key) }
    }
  }
}
