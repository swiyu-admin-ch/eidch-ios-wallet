import BITAnyCredentialFormat
import BITCore
import BITCrypto
import BITJWT
import BITSwiyuSharedKMP
import FactoryKit
import Foundation

extension Container {

  // MARK: Public

  public var openID4VCIRepository: Factory<OpenID4VCIRepositoryProtocol> {
    self { OpenID4VCIRepository() }
  }

  public var openID4VPRepository: Factory<OpenID4VPRepositoryProtocol> {
    self { OpenID4VPRepository() }
  }

  public var fetchAnyVerifiableCredentialUseCase: Factory<FetchAnyVerifiableCredentialUseCaseProtocol> {
    self { FetchAnyVerifiableCredentialUseCase() }
  }

  public var refreshAnyVerifiableCredentialUseCase: Factory<RefreshAnyVerifiableCredentialUseCaseProtocol> {
    self { RefreshAnyVerifiableCredentialUseCase() }
  }

  public var issuanceDPoPKeyRepository: Factory<IssuanceDPoPKeyRepositoryProtocol> {
    self { IssuanceDPoPKeyRepository() }
  }

  public var authorizationRequestService: Factory<AuthorizationRequestServiceProtocol> {
    self { AuthorizationRequestService() }
  }

  public var authorizationRequestValidator: Factory<AuthorizationRequestValidatorProtocol> {
    self { AuthorizationRequestValidator() }
  }

  public var preferredKeyBindingAlgorithmsOrdered: Factory<[JWTAlgorithm]> {
    self { [.ES256] }
  }

  public var supportedDPoPSigningAlgorithms: Factory<[JWTAlgorithm]> {
    self { [.ES256] }
  }

  public var credentialOfferInvitationUrlValidator: Factory<CredentialOfferInvitationUrlValidatorProtocol> {
    self { CredentialOfferInvitationUrlValidator() }
  }

  public var createCredentialOfferUseCase: Factory<CreateCredentialOfferUseCaseProtocol> {
    self { CreateCredentialOfferUseCase() }
  }

  public var encryptionSupportedCurves: Factory<[String]> {
    self { ["P-256"] }
  }

  public var isBatchIssuanceEnabled: Factory<Bool> {
    self { false }
  }

  public var actorIdentityValidator: Factory<ActorIdentityValidatorProtocol> {
    self { ActorIdentityValidator() }
  }

  public var credentialEncryptionContextGenerator: Factory<CredentialEncryptionContextGeneratorProtocol> {
    self { CredentialEncryptionContextGenerator() }
  }

  public var authorizationResponseEncryptionGenerator: Factory<AuthorizationResponseEncryptionGeneratorProtocol> {
    self { AuthorizationResponseEncryptionGenerator() }
  }

  public var dpopGenerator: Factory<DPoPGeneratorProtocol> {
    self { DPoPGenerator() }
  }

  public var jwkGenerator: Factory<JWKGeneratorProtocol> {
    self { JWKGenerator() }
  }

  // MARK: Internal

  var oAuthErrorParser: Factory<OAuthErrorParserProtocol> {
    self { OAuthErrorParser() }
  }

  var openID4VCIErrorParser: Factory<OpenID4VCIErrorParserProtocol> {
    self { OpenID4VCIErrorParser() }
  }

  var typeMetadataService: Factory<TypeMetadataServiceProtocol> {
    self { TypeMetadataService() }
  }

  var vcSchemaService: Factory<VcSchemaServiceProtocol> {
    self { VcSchemaService() }
  }

  var authorizationRequestUrlParser: Factory<AuthorizationRequestUrlParserProtocol> {
    self { AuthorizationRequestUrlParser() }
  }

  var jsonSchemaValidator: Factory<JsonSchemaValidatorProtocol> {
    self { JsonSchemaValidator() }
  }

  var vcSdJwtSchemaValidator: Factory<VcSdJwtSchemaValidatorProtocol> {
    self { VcSdJwtSchemaValidator() }
  }

  var credentialResponseEncryptionKeyRepository: Factory<CredentialResponseEncryptionKeyRepositoryProtocol> {
    self { CredentialResponseEncryptionKeyRepository() }
  }

  var sdJwtBatchCredentialConsistencyValidator: Factory<SdJwtBatchCredentialConsistencyValidatorProtocol> {
    self { SdJwtBatchCredentialConsistencyValidator() }
  }

  var sdJwtCredentialConsistencyChecker: Factory<SdJwtCredentialConsistencyCheckerProtocol> {
    self { SdJwtCredentialConsistencyChecker() }
  }

}

// MARK: - AnyFetcher

extension Container {

  // MARK: Public

  public var anyVpTokenGenerator: Factory<AnyVpTokenGeneratorProtocol> {
    self { AnyVpTokenGenerator() }
  }

  public var fetchVcMetadataUseCase: Factory<FetchVcMetadataUseCaseProtocol> {
    self { FetchVcMetadataUseCase() }
  }

  // MARK: Internal

  var anyFetchCredentialDispatcher: Factory<[CredentialFormat: FetchAnyCredentialUseCaseProtocol]> {
    self {
      let fetchVcSdJwtCredentialUseCase = FetchVcSdJwtCredentialUseCase()
      return [
        CredentialFormat.vcSdJwt: fetchVcSdJwtCredentialUseCase,
        CredentialFormat.dcSdJwt: fetchVcSdJwtCredentialUseCase,
      ]
    }
  }

  var anyVpTokenGeneratorDispatcher: Factory<[CredentialFormat: AnyVpTokenGeneratorProtocol]> {
    self {
      let vcSdJwtVpTokenGenerator = VcSdJwtVpTokenGenerator()
      return [
        CredentialFormat.vcSdJwt: vcSdJwtVpTokenGenerator,
        CredentialFormat.dcSdJwt: vcSdJwtVpTokenGenerator,
      ]
    }
  }

  var fetchVcMetadataForAnyCredentialDispatcher: Factory<[CredentialFormat: FetchVcMetadataForCredentialUseCaseProtocol]> {
    self {
      let fetchVcMetadataForVcSdJwtUseCase = FetchVcMetadataForVcSdJwtUseCase()
      return [
        CredentialFormat.vcSdJwt: fetchVcMetadataForVcSdJwtUseCase,
        CredentialFormat.dcSdJwt: fetchVcMetadataForVcSdJwtUseCase,
      ]
    }
  }
}

// MARK: - VcStatus

extension Container {

  // MARK: Public

  public var statusValidators: Factory<[AnyStatusType: any AnyStatusCheckValidatorProtocol]> {
    self {
      [
        AnyStatusType.tokenStatusList: self.tokenStatusListValidator(),
      ]
    }
  }

  // MARK: Internal

  var tokenStatusListDecoder: Factory<TokenStatusListDecoderProtocol> {
    self { TokenStatusListDecoder() }
  }

  var tokenStatusListByteDecoder: Factory<TokenStatusListByteDecoderProtocol> {
    self { TokenStatusListByteDecoder() }
  }

  var tokenStatusListValidator: Factory<AnyStatusCheckValidatorProtocol> {
    self { TokenStatusListValidator() }
  }

}

// MARK: - Trust statement

extension Container {

  // MARK: Public

  public var trustStatementRepository: Factory<TrustStatementRepositoryProtocol> {
    self { TrustStatementRepository() }
  }

  public var trustRegistryMapping: Factory<[String: String]> {
    self {
      [
        self.baseRegistry(): self.trustRegistry(),
        self.baseRegistryInt(): self.trustRegistryInt(),
      ]
    }
  }

  public var statusRegistryMapping: Factory<[String: String]> {
    self {
      [
        self.baseRegistry(): self.statusRegistry(),
        self.baseRegistryInt(): self.statusRegistryInt(),
      ]
    }
  }

  public var trustRegistryTrustedDids: Factory<TrustRegistryTrustedDids> {
    self {
      [
        self.trustRegistry(): self.trustStatementTrustedDids(
          trustStatementIssuer: self.trustStatementIssuerProd(),
          publicTransparencyStatementIssuer: self.publicTransparencyStatementIssuerProd()),
        self.trustRegistryInt(): self.trustStatementTrustedDids(
          trustStatementIssuer: self.trustStatementIssuerIntProd(),
          publicTransparencyStatementIssuer: self.publicTransparencyStatementIssuerIntProd()),
      ]
    }
  }

  public var trustRegistryUrlMapper: Factory<TrustRegistryUrlMapperProtocol> {
    self { TrustRegistryUrlMapper() }
  }

  public var trustStatementValidator: Factory<TrustStatementValidatorProtocol> {
    self { TrustStatementValidator() }
  }

  public var validateVerificationAuthorizationTrustStatementUseCase: Factory<ValidateVerificationAuthorizationTrustStatementUseCaseProtocol> {
    self { ValidateVerificationAuthorizationTrustStatementUseCase() }
  }

  // MARK: Internal

  var protectedVerificationClaims: Factory<[String]> {
    self { ["personal_administrative_number"] }
  }

  // MARK: Private

  private var baseRegistryInt: Factory<String> {
    self { "identifier-reg.trust-infra.swiyu-int.admin.ch" }
  }

  private var trustRegistryInt: Factory<String> {
    self { "trust-reg.trust-infra.swiyu-int.admin.ch" }
  }

  private var statusRegistryInt: Factory<String> {
    self { "status-reg.trust-infra.swiyu-int.admin.ch" }
  }

  private var baseRegistry: Factory<String> {
    self { "identifier-reg.trust-infra.swiyu.admin.ch" }
  }

  private var trustRegistry: Factory<String> {
    self { "trust-reg.trust-infra.swiyu.admin.ch" }
  }

  private var statusRegistry: Factory<String> {
    self { "status-reg.trust-infra.swiyu.admin.ch" }
  }

  private var trustStatementIssuerProd: Factory<String> {
    self { "did:webvh:QmaemSxuZiADoV3F5aBxyvemrUgbWURCv67KU222midYSo:identifier-reg.trust-infra.swiyu.admin.ch:api:v1:did:cc6c0cc8-0743-4cf0-a6b8-c87e30c78d31" }
  }

  private var publicTransparencyStatementIssuerProd: Factory<String> {
    self { "did:webvh:QmUtTiwizd74sn8vv2XfsjjrzjaEuPTbgeT2u3MpFCCqHu:identifier-reg.trust-infra.swiyu.admin.ch:api:v1:did:82b5f3c4-ce00-464d-bc45-b28d3a04ee73" }
  }

  private var trustStatementIssuerIntProd: Factory<String> {
    self { "did:webvh:QmdVPcfEJgvQAJKEjaTWAhskT1kc59KZQiXNenqHBB7iH5:identifier-reg.trust-infra.swiyu-int.admin.ch:api:v1:did:4c131dc4-ced1-454b-bbd4-9401c7512e37" }
  }

  private var publicTransparencyStatementIssuerIntProd: Factory<String> {
    self { "did:webvh:QmNTHuhETA3u2ypoujoaEMaZGKf5HpPwkV6ktfgzu7JzMp:identifier-reg.trust-infra.swiyu-int.admin.ch:api:v1:did:5e5de412-0e7d-4982-a0ed-bd55a0f25a04" }
  }

  private func trustStatementTrustedDids(
    trustStatementIssuer: String,
    publicTransparencyStatementIssuer: String)
    -> [String: [String]]
  {
    [
      TrustStatementType.verificationQueryPublic: [publicTransparencyStatementIssuer],
      TrustStatementType.identity: [trustStatementIssuer],
      TrustStatementType.protectedIssuanceTrustList: [trustStatementIssuer],
      TrustStatementType.protectedIssuanceAuthorization: [trustStatementIssuer],
      TrustStatementType.nonComplianceTrustList: [trustStatementIssuer],
      TrustStatementType.protectedVerificationAuthorization: [trustStatementIssuer],
    ]
  }
}
