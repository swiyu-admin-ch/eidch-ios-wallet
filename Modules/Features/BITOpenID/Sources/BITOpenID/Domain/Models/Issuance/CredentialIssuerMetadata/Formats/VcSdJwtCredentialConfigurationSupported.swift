import BITAnyCredentialFormat
import BITCore
import BITJWT
import Foundation

// MARK: - CredentialIssuerMetadata.VcSdJwtCredentialConfigurationSupported

extension CredentialIssuerMetadata {

  /// `vc+sd-jwt` and `dc+sd-jwt` implementation of the `credential_configurations_supported`
  /// https://openid.net/specs/openid-4-verifiable-credential-issuance-1_0-ID1.html#name-credential-issuer-metadata-6
  public struct VcSdJwtCredentialConfigurationSupported: AnyCredentialConfigurationSupported, Decodable, Equatable, Changeable, Sendable {

    // MARK: Lifecycle

    init(
      format: CredentialFormat,
      scope: String? = nil,
      cryptographicBindingMethodsSupported: [CryptographicBindingMethod]? = nil,
      credentialSigningAlgValuesSupported: [String]? = nil,
      vct: String,
      vctIntegrity: String? = nil,
      vctMetadataUri: String? = nil,
      vctMetadataUriIntegrity: String? = nil,
      protectedIssuanceAuthorizationTrustStatements: [ProtectedIssuanceAuthorizationTrustStatement] = [],
      proofTypesSupported: [ProofType] = [],
      credentialMetadata: CredentialMetadata? = nil,
      credentialRefreshDisabled: Bool = true)
    {
      self.format = format
      self.scope = scope
      self.cryptographicBindingMethodsSupported = cryptographicBindingMethodsSupported
      self.credentialSigningAlgValuesSupported = credentialSigningAlgValuesSupported
      self.vct = vct
      self.vctIntegrity = vctIntegrity
      self.vctMetadataUri = vctMetadataUri
      self.vctMetadataUriIntegrity = vctMetadataUriIntegrity
      self.protectedIssuanceAuthorizationTrustStatements = protectedIssuanceAuthorizationTrustStatements
      self.proofTypesSupported = proofTypesSupported
      self.credentialMetadata = credentialMetadata
      self.credentialRefreshDisabled = credentialRefreshDisabled
    }

    public init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)

      format = try container.decode(CredentialFormat.self, forKey: .format)

      vct = try container.decode(String.self, forKey: .vct)
      vctIntegrity = try container.decodeIfPresent(String.self, forKey: .vctIntegrity)
      vctMetadataUri = try container.decodeIfPresent(String.self, forKey: .vctMetadataUri)
      vctMetadataUriIntegrity = try container.decodeIfPresent(String.self, forKey: .vctMetadataUriIntegrity)
      scope = try container.decodeIfPresent(String.self, forKey: .scope)
      protectedIssuanceAuthorizationTrustStatements = if let statement = try container.decodeIfPresent(String.self, forKey: .protectedIssuanceAuthorizationTrustStatement) {
        try [JWSDecoder().decode(ProtectedIssuanceAuthorizationTrustStatementJWT.self, from: Data(statement.utf8))]
      } else {
        []
      }

      let cryptographicBindingMethods = try container.decodeIfPresent([String].self, forKey: .cryptographicBindingMethodsSupported)
      cryptographicBindingMethodsSupported = cryptographicBindingMethods?.compactMap { CryptographicBindingMethod(rawValue: $0) }
      if cryptographicBindingMethods != nil, cryptographicBindingMethodsSupported?.isEmpty == true {
        throw AnyCredentialConfigurationSupportedError.invalidCryptographicBindingMethod
      }
      credentialSigningAlgValuesSupported = try container.decodeIfPresent([String].self, forKey: .credentialSigningAlgValuesSupported)

      var proofTypes = [ProofType]()
      if let rawProofTypesContainer = try? container.nestedContainer(keyedBy: DynamicCodingKey.self, forKey: .proofTypesSupported) {
        if !rawProofTypesContainer.allKeys.isEmpty {
          let proofTypesContainer = try container.nestedContainer(keyedBy: ProofType.CodingKeys.self, forKey: .proofTypesSupported)
          if let jwt = try proofTypesContainer.decodeIfPresent(JwtProofType.self, forKey: .jwt) {
            proofTypes.append(.jwt(jwt))
          }
          if proofTypes.isEmpty { throw VcSdJwtCredentialConfigurationSupportedError.invalidProofType }
        }
      } else {
        guard cryptographicBindingMethods == nil else {
          throw VcSdJwtCredentialConfigurationSupportedError.invalidProofType
        }
      }
      proofTypesSupported = proofTypes

      credentialMetadata = try container.decodeIfPresent(CredentialMetadata.self, forKey: .credentialMetadata)
      credentialRefreshDisabled = try container.decodeIfPresent(Bool.self, forKey: .credentialRefreshDisabled) ?? false
    }

    // MARK: Public

    public let format: CredentialFormat
    public let scope: String?
    public let cryptographicBindingMethodsSupported: [CryptographicBindingMethod]?
    public let credentialSigningAlgValuesSupported: [String]?

    public let vct: String
    public let vctIntegrity: String?
    public let vctMetadataUri: String?
    public let vctMetadataUriIntegrity: String?
    public let protectedIssuanceAuthorizationTrustStatements: [ProtectedIssuanceAuthorizationTrustStatement]

    public let proofTypesSupported: [ProofType]

    public let credentialMetadata: CredentialMetadata?
    public var credentialRefreshDisabled: Bool

    public var vcSchemaId: String {
      vct
    }

    // MARK: Internal

    enum CodingKeys: String, CodingKey {
      case vct
      case vctIntegrity = "vct#integrity"
      case vctMetadataUri = "vct_metadata_uri"
      case vctMetadataUriIntegrity = "vct_metadata_uri#integrity"
      case format
      case scope
      case protectedIssuanceAuthorizationTrustStatement = "protected_issuance_authorization_trust_statement"
      case cryptographicBindingMethodsSupported = "cryptographic_binding_methods_supported"
      case credentialSigningAlgValuesSupported = "credential_signing_alg_values_supported"
      case proofTypesSupported = "proof_types_supported"
      case credentialMetadata = "credential_metadata"
      case credentialRefreshDisabled = "credential_refresh_disabled"
    }

    enum VcSdJwtCredentialConfigurationSupportedError: String, AppError {
      case invalidProofType = "VS300"

      var failureReason: String? {
        switch self {
        case .invalidProofType: "Credential issuer metdata has invalid proof type"
        }
      }
    }
  }
}
