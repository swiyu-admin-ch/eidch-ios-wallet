import BITCredential
import BITCredentialShared

public enum IssuanceResult: Sendable {
  case credential(VerifiableCredential)
  case deferred
}
