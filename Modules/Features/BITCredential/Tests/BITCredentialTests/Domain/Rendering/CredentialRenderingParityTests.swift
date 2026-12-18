import BITClaimsPathPointer
import BITCore
import BITEntities
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITJWT
@testable import BITOca
@testable import BITOpenID
@testable import BITSdJWT

// MARK: - CredentialRenderingParityTests

@Suite(.container, .serialized)
struct CredentialRenderingParityTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    inMemoryRealm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    let createAnyCredentialUseCase = CreateAnyCredentialUseCaseProtocolSpy()
    createAnyCredentialUseCase.executeFromFormatReturnValue = anyCredential
    Container.shared.createAnyCredentialUseCase.register { createAnyCredentialUseCase }

    self.createAnyCredentialUseCase = createAnyCredentialUseCase
    generator = CredentialGenerator()
    repository = CredentialRepository()
  }

  // MARK: Internal

  @Test
  func generate_thenRead_oca_projectsTheGeneratedDisplays() async throws {
    let generated = try await generate(rawOcaBundle: OcaBundle.Mock.chasseralData)

    let read = try await readBack(generated)

    #expect(!read.displays.isEmpty)
    #expect(read.displays.map(DisplayFields.init) == generated.displays.map { DisplayFields($0.resolvePathTemplate(with: generated.clusters)) })
    #expect(read.issuerDisplays.map(IssuerDisplayFields.init) == generated.issuerDisplays.map(IssuerDisplayFields.init))
  }

  @Test
  func generate_thenRead_metadata_projectsTheGeneratedDisplays() async throws {
    let generated = try await generate()

    let read = try await readBack(generated)

    #expect(read.displays.map(\.name) == CredentialIssuerMetadata.Mock.sampleCredentialNames)
    #expect(read.displays.map(DisplayFields.init) == generated.displays.map { DisplayFields($0.resolvePathTemplate(with: generated.clusters)) })
    #expect(read.issuerDisplays.map(IssuerDisplayFields.init) == generated.issuerDisplays.map(IssuerDisplayFields.init))
  }

  @Test
  func generate_thenReadDetail_oca_matchesTheCardAndTheGeneratedClaims() async throws {
    let credential = claimsCredential(["string": "value", "int": 42, "boolean": true, "object": ["claim": "nested"]])
    let generated = try await generate(credential, rawOcaBundle: OcaBundle.Mock.chasseralData)

    try await expectSinglePassParity(with: generated)
  }

  @Test
  func generate_thenReadDetail_metadata_matchesTheCardAndTheGeneratedClaims() async throws {
    let credential = claimsCredential(["claim_1": "value 1", "claim_2": "value 2"])
    let generated = try await generate(credential)

    try await expectSinglePassParity(with: generated)
  }

  // MARK: Private

  private struct DisplayFields: Equatable {
    init(_ display: CredentialDisplay) {
      name = display.name
      backgroundColor = display.backgroundColor
      theme = display.theme
      locale = display.locale
      logoAltText = display.logoAltText
      logoBase64 = display.logoBase64
      summary = display.summary
    }

    let name: String?
    let backgroundColor: String?
    let theme: String?
    let locale: UserLocale?
    let logoAltText: String?
    let logoBase64: Data?
    let summary: String?
  }

  private struct IssuerDisplayFields: Equatable {
    init(_ display: CredentialIssuerDisplay) {
      name = display.name
      locale = display.locale
      image = display.image
    }

    let name: String?
    let locale: UserLocale?
    let image: Data?
  }

  private struct ClusterFields: Equatable {
    init(_ cluster: CredentialClaimCluster) {
      path = cluster.path
      order = cluster.order
      isSensitive = cluster.isSensitive
      displays = cluster.displays.map { LocalizedFields(locale: $0.locale, name: $0.name, value: nil) }.sorted(by: LocalizedFields.byLocale)
      claims = cluster.claims.map(ClaimFields.init).sorted { ($0.order, "\($0.path)") < ($1.order, "\($1.path)") }
      childClusters = cluster.childClusters.map(ClusterFields.init).sorted { ($0.order, "\($0.path)") < ($1.order, "\($1.path)") }
    }

    let path: ClaimsPathPointer
    let order: Int
    let isSensitive: Bool
    let displays: [LocalizedFields]
    let claims: [ClaimFields]
    let childClusters: [ClusterFields]
  }

  private struct ClaimFields: Equatable {
    init(_ claim: CredentialClaim) {
      path = claim.path
      value = claim.value
      valueType = claim.valueType
      valueDisplayInfo = claim.valueDisplayInfo
      order = claim.order
      isSensitive = claim.isSensitive
      displays = claim.displays.map { LocalizedFields(locale: $0.locale, name: $0.name, value: $0.value) }.sorted(by: LocalizedFields.byLocale)
    }

    let path: ClaimsPathPointer
    let value: String?
    let valueType: String
    let valueDisplayInfo: String?
    let order: Int
    let isSensitive: Bool
    let displays: [LocalizedFields]
  }

  private struct LocalizedFields: Equatable {
    let locale: UserLocale?
    let name: String?
    let value: String?

    static func byLocale(_ lhs: Self, _ rhs: Self) -> Bool {
      (lhs.locale ?? "") < (rhs.locale ?? "")
    }
  }

  private let inMemoryRealm: Realm
  private let anyCredential = MockAnyCredential()
  private let createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy
  private let generator: CredentialGenerator
  private let repository: CredentialRepository

  private func claimsCredential(_ claims: JSON) -> AnyCredentialSpy {
    let credential = AnyCredentialSpy()
    credential.format = .vcSdJwt
    credential.issuer = anyCredential.issuer
    credential.raw = anyCredential.raw
    credential.vcSchemaId = "vct"
    credential.getClaimsJSONReturnValue = claims
    createAnyCredentialUseCase.executeFromFormatReturnValue = credential
    return credential
  }

  private func generate(
    _ credential: (any AnyCredential)? = nil,
    rawOcaBundle: RawOcaBundle? = nil,
    metadata: Data = CredentialIssuerMetadata.Mock.sampleData)
    async throws -> VerifiableCredential
  {
    let metadataJws = try JWSDecoder().decode(CredentialIssuerMetadataJWT.self, from: CredentialIssuerMetadata.Mock.jws(from: metadata))
    return try await generator.generate(
      for: [CredentialWithKeyBinding(credential: credential ?? anyCredential, keyBinding: nil)],
      rawOcaBundle: rawOcaBundle,
      rawVcSchema: nil,
      metadataWrapper: CredentialIssuerMetadataWrapper(credentialConfigurationId: CredentialIssuerMetadata.Mock.sampleConfigurationId, metadataJws: metadataJws),
      authentication: CredentialAuthentication(accessToken: "accessToken"))
  }

  private func expectSinglePassParity(with generated: VerifiableCredential, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    let card = try await readBack(generated)
    let singlePass = try #require(try await GetCredentialDetailUseCase()(id: card.id) as? VerifiableCredential)

    #expect(!generated.clusters.isEmpty, sourceLocation: sourceLocation)
    #expect(singlePass.displays.map(DisplayFields.init) == card.displays.map(DisplayFields.init), sourceLocation: sourceLocation)
    #expect(
      singlePass.issuerDisplays.map(IssuerDisplayFields.init) == card.issuerDisplays.map(IssuerDisplayFields.init),
      sourceLocation: sourceLocation)
    #expect(singlePass.clusters.map(ClusterFields.init) == generated.clusters.map(ClusterFields.init), sourceLocation: sourceLocation)
  }

  private func readBack(_ credential: VerifiableCredential) async throws -> VerifiableCredential {
    let created = try await repository.create(verifiableCredential: credential)
    return try #require(try await GetCredentialListUseCase()().first { $0.id == created.id } as? VerifiableCredential)
  }
}
