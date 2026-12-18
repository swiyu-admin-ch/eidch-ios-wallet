import BITClaimsPathPointer
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITEntities

@Suite(.container, .serialized)
struct Schema36To38MigrationTests {

  // MARK: Internal

  @Test
  func store_migratesVerifiableCredentialsToTheExpectedContents() async throws {
    let expectedContents = try prepareStore()

    let repository = CredentialRepository()
    let migrated = try await repository.getAll().compactMap { $0 as? VerifiableCredential }

    #expect(expectedContents.verifiableCredentials.count(where: { $0.rawCredentialData?.rawVcSchema != nil }) == 2)
    #expect(Set(migrated.map(\.id)) == Set(expectedContents.verifiableCredentials.map(\.id)))
    for expected in expectedContents.verifiableCredentials {
      let credential = try #require(migrated.first { $0.id == expected.id })
      #expect(credential.createdAt == expected.createdAt)
      #expect(credential.refreshedAt == expected.refreshedAt)
      #expect(credential.lastRefreshAttemptAt == expected.lastRefreshAttemptAt)
      #expect(credential.progressionState == expected.progressionState)
      #expect(credential.format.rawValue == expected.format)
      #expect(credential.issuerUrl == expected.issuerUrl)
      #expect(credential.selectedConfigurationId == expected.selectedConfigurationId)
      #expect(credential.issuer == expected.issuer)
      #expect(credential.validFrom == expected.validFrom)
      #expect(credential.validUntil == expected.validUntil)
      #expect(credential.authentication == expected.authentication)
      expectMedia(credential.media, match: expected.rawCredentialData)
      expectBundleItems(credential.bundleItems, match: expected)
    }
  }

  @Test
  func store_credentialsWithRawData_renderTheExpectedCardAndClaims() async throws {
    let expectedContents = try prepareStore()
    let withRawData = expectedContents.verifiableCredentials.filter { $0.rawCredentialData != nil }

    let cards = try await GetCredentialListUseCase()().compactMap { $0 as? VerifiableCredential }

    #expect(withRawData.count == 5)
    for expected in withRawData {
      let card = try #require(cards.first { $0.id == expected.id })
      let detail = try #require(try await GetCredentialDetailUseCase()(id: expected.id) as? VerifiableCredential)
      let expectedDisplays = expected.displays.map { DisplayFields($0.resolvePathTemplate(with: expected.clusters)) }
      let expectedIssuerDisplays = expected.issuerDisplays.map(IssuerDisplayFields.init)
      #expect(!expected.displays.isEmpty && !expected.issuerDisplays.isEmpty && !expected.clusters.isEmpty)
      #expect(card.displays.map(DisplayFields.init) == expectedDisplays)
      #expect(card.issuerDisplays.map(IssuerDisplayFields.init) == expectedIssuerDisplays)
      #expect(detail.displays.map(DisplayFields.init) == expectedDisplays)
      #expect(detail.issuerDisplays.map(IssuerDisplayFields.init) == expectedIssuerDisplays)
      #expect(ClusterFields.sorted(detail.clusters) == ClusterFields.sorted(expected.clusters))
    }
  }

  @Test
  func store_credentialsWithoutRawData_migrateWithoutCardOrClaims() async throws {
    let expectedContents = try prepareStore()
    let withoutRawData = expectedContents.verifiableCredentials.filter { $0.rawCredentialData == nil }

    let migrated = try await CredentialRepository().getAll().compactMap { $0 as? VerifiableCredential }

    #expect(withoutRawData.count == 3)
    for expected in withoutRawData {
      let credential = try #require(migrated.first { $0.id == expected.id })
      #expect(!expected.displays.isEmpty && !expected.issuerDisplays.isEmpty && !expected.clusters.isEmpty)
      let rendered = await Container.shared.credentialRenderer().render(credential)
      #expect(rendered.displays.isEmpty)
      #expect(rendered.issuerDisplays.isEmpty)
      #expect(try #require(try await GetCredentialDetailUseCase()(id: credential.id) as? VerifiableCredential).clusters.isEmpty)
    }
  }

  @Test
  func store_migratesDeferredCredentialsToTheExpectedContents() async throws {
    let expectedContents = try prepareStore()

    let migrated = try await CredentialRepository().getAll().compactMap { $0 as? DeferredCredential }

    #expect(expectedContents.deferredCredentials.count(where: { $0.rawCredentialData?.rawVcSchema != nil }) == 2)
    #expect(Set(migrated.map(\.id)) == Set(expectedContents.deferredCredentials.map(\.id)))
    for expected in expectedContents.deferredCredentials {
      let credential = try #require(migrated.first { $0.id == expected.id })
      #expect(credential.transactionId == expected.transactionId)
      #expect(credential.createdAt == expected.createdAt)
      #expect(credential.progressionState.rawValue == expected.progressionState)
      #expect(credential.format.rawValue == expected.format)
      #expect(credential.issuerUrl == expected.issuerUrl)
      #expect(credential.selectedConfigurationId == expected.selectedConfigurationId)
      #expect(credential.pollingInterval == expected.pollingInterval)
      #expect(credential.polledAt == expected.polledAt)
      #expect(credential.keyBindings.map(\.id) == expected.keyBindings.map(\.id))
      expectMedia(credential.media, match: expected.rawCredentialData)
      #expect(credential.authentication == expected.authentication)
      #expect(credential.issuerDid == nil)

      let rendered = await Container.shared.credentialRenderer().render(credential)
      #expect(!expected.displays.isEmpty && !expected.issuerDisplays.isEmpty)
      #expect(rendered.displays.map(DisplayFields.init) == expected.displays.map(DisplayFields.init))
      #expect(rendered.issuerDisplays.map(IssuerDisplayFields.init) == expected.issuerDisplays.map(IssuerDisplayFields.init))
    }
  }

  @Test
  func store_emptiesTheStagingAndKeepsEveryOtherRow() throws {
    _ = try prepareStore()
    let realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    #expect(realm.objects(VerifiableCredentialEntity.self).isEmpty)
    #expect(realm.objects(DeferredCredentialEntity.self).isEmpty)
    #expect(realm.objects(BundleItemEntity.self).isEmpty)
    #expect(realm.objects(BatchDataEntity.self).isEmpty)
    #expect(realm.objects(CredentialKeyBindingEntity.self).isEmpty)
    #expect(realm.objects(DPoPBindingEntity.self).isEmpty)
    #expect(realm.objects(CredentialRenderingEntity.self).isEmpty)
    #expect(realm.objects(CredentialClaimEntity.self).isEmpty)
    #expect(realm.objects(CredentialEntity.self).allSatisfy { $0.credentialRendering == nil })
    #expect(realm.objects(CredentialEntity.self).count == 12)
    #expect(realm.objects(CredentialEntity.self).allSatisfy { !$0.batches.isEmpty && $0.rawCredentialData == nil })
    #expect(realm.objects(CredentialActivityEntity.self).isEmpty)
    #expect(realm.objects(ImageEntity.self).isEmpty)
    #expect(realm.objects(MediaEntity.self).allSatisfy { !$0.batches.isEmpty })
    #expect(realm.objects(EIDRequestCaseEntity.self).first?.credential?.isDeferred == true)
    #expect(Set(realm.objects(MediaEntity.self).map(\.contentHash)).count == realm.objects(MediaEntity.self).count)
  }

  @Test
  func store_softwareKeyBindingStoresItsIdAsAlias_notTheLegacyKeyBytes() throws {
    _ = try prepareStore()
    let realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())
    let id = try #require(UUID(uuidString: "F0DC062F-9D2E-4E6D-A236-6C151B5DA9B4"))

    let keyBinding = try #require(realm.object(ofType: KeyBindingEntity.self, forPrimaryKey: id))
    #expect(keyBinding.bindingType == .software)
    #expect(keyBinding.keychainAlias == id.uuidString)

    #expect(realm.objects(KeyBindingEntity.self).allSatisfy { $0.keychainAlias == $0.id.uuidString })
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
      childClusters = Self.sorted(cluster.childClusters)
    }

    let path: ClaimsPathPointer
    let order: Int
    let isSensitive: Bool
    let displays: [LocalizedFields]
    let claims: [ClaimFields]
    let childClusters: [ClusterFields]

    static func sorted(_ clusters: [CredentialClaimCluster]) -> [ClusterFields] {
      clusters.map(ClusterFields.init).sorted { ($0.order, "\($0.path)") < ($1.order, "\($1.path)") }
    }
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

  private func prepareStore() throws -> Schema36ExpectedContents {
    Container.shared.trustEnvironmentDidRegex.register { #/.*/# }
    let storeURL = try #require(Realm.Mock.schema36Store)
    let expectedContentsURL = try #require(Realm.Mock.schema36ExpectedContents)
    let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).realm")
    try FileManager.default.copyItem(at: storeURL, to: fileURL)

    var configuration = Container.shared.realmDataStoreConfiguration()
    configuration.fileURL = fileURL
    let storeConfiguration = configuration
    Container.shared.realmDataStoreConfiguration.register { storeConfiguration }

    return try JSONDecoder().decode(Schema36ExpectedContents.self, from: Data(contentsOf: expectedContentsURL))
  }

  private func expectMedia(
    _ media: [CredentialMedia],
    match expected: ExpectedRawCredentialData?,
    sourceLocation: SourceLocation = #_sourceLocation)
  {
    #expect(media.first { $0.kind == .issuerMetadata }?.data == expected?.rawOIDMetadata, sourceLocation: sourceLocation)
    #expect(media.first { $0.kind == .ocaBundle }?.data == expected?.rawOcaBundle, sourceLocation: sourceLocation)
    #expect(media.filter { $0.kind == .jsonSchema }.map(\.data) == (expected?.rawVcSchema).map { [$0] } ?? [], sourceLocation: sourceLocation)
  }

  private func expectBundleItems(
    _ bundleItems: [BundleItem],
    match expected: ExpectedVerifiableCredential,
    sourceLocation: SourceLocation = #_sourceLocation)
  {
    #expect(Set(bundleItems.map(\.id)) == Set(expected.bundleItems.map(\.id)), sourceLocation: sourceLocation)

    for expectedItem in expected.bundleItems {
      guard let item = bundleItems.first(where: { $0.id == expectedItem.id }) else { continue }
      #expect(item.payload == expectedItem.payload, sourceLocation: sourceLocation)
      #expect(item.presented == expectedItem.presented, sourceLocation: sourceLocation)
      #expect(item.keyBinding?.id == expectedItem.keyBinding?.id, sourceLocation: sourceLocation)
      if ["valid", "suspended", "revoked", "unknown"].contains(expectedItem.status) {
        #expect(item.status.rawValue == expectedItem.status, sourceLocation: sourceLocation)
      }
    }

    let expectedNextItem = expected.bundleItems.first { $0.id == expected.nextPresentableBundleItemId }
    if expectedNextItem?.presented == false || expected.bundleItems.allSatisfy(\.presented) {
      #expect(bundleItems.first?.id == expected.nextPresentableBundleItemId, sourceLocation: sourceLocation)
    }
  }
}
