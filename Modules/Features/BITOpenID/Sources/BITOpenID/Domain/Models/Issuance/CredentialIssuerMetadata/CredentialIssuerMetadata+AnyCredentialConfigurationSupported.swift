import BITAnyCredentialFormat
import BITCore
import Foundation

extension CredentialIssuerMetadata {

  // MARK: Public

  /// This protocol is needed in order to make the `credential_configurations_supported`property  format agnostic
  public protocol AnyCredentialConfigurationSupported: Equatable, Sendable {
    var format: CredentialFormat { get }
    var vcSchemaId: String { get }
    var scope: String? { get }
    var protectedIssuanceAuthorizationTrustStatements: [ProtectedIssuanceAuthorizationTrustStatement] { get }
    var cryptographicBindingMethodsSupported: [CryptographicBindingMethod]? { get }
    var credentialSigningAlgValuesSupported: [String]? { get }
    var proofTypesSupported: [ProofType] { get }
    var credentialMetadata: CredentialMetadata? { get }
    var credentialRefreshDisabled: Bool { get }

    init(from decoder: Decoder) throws
  }

  // MARK: Internal

  enum AnyCredentialConfigurationSupportedError: String, AppError {
    case invalidProofType = "AC300"
    case invalidCryptographicBindingMethod = "AC301"

    var failureReason: String? {
      switch self {
      case .invalidProofType: "Credential issuer metadata has invalid proof type"
      case .invalidCryptographicBindingMethod: "Credential issuer metadata has invalid cryptographic binding method"
      }
    }
  }

}
