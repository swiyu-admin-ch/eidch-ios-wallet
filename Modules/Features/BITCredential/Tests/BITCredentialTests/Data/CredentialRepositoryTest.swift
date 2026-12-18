import BITCore
import BITCrypto
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITEntities
@testable import BITJWT
@testable import BITOpenID
@testable import BITSdJWT
@testable import BITTestingCore
@testable import BITVault

// swiftlint:disable force_unwrapping

// MARK: - CredentialRepositoryTest

@Suite(.container, .serialized)
struct CredentialRepositoryTest {

  // MARK: Lifecycle

  init() {
    Container.shared.configureInMemoryDataStore()

    let keyManagerSpy = KeyManagerProtocolSpy()
    Container.shared.keyManager.register { keyManagerSpy }

    self.keyManagerSpy = keyManagerSpy
    repository = CredentialRepository()
  }

  // MARK: Internal

  /// The four places a credential can hold a key pair the repository has to clean up on delete.
  enum KeyPairOwner: CaseIterable {
    case verifiableCredentialKeyBinding
    case deferredCredentialKeyBinding
    case verifiableCredentialDPoPBinding
    case deferredCredentialDPoPBinding
  }

  enum KeyDeletionFailure: CaseIterable {
    case unknownAlgorithm
    case keyManagerThrows

    var expectedDeleteKeyPairCallsCount: Int {
      switch self {
      case .unknownAlgorithm: 0
      case .keyManagerThrows: 1
      }
    }
  }

  let issuerUrl = URL(string: "https://issuer.domain.ch")!
  let formatMock = CredentialFormat.vcSdJwt

  let repository: CredentialRepositoryProtocol
  let keyManagerSpy: KeyManagerProtocolSpy

  static func jsonMetadataMedia(_ metadata: Data) throws -> CredentialMedia {
    try CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.json.rawValue, data: CredentialIssuerMetadata.Mock.jwtPayload(from: metadata))
  }

  func makeMetadataRenderedCredential() throws -> VerifiableCredential {
    var credential = makeVerifiableCredential(bundleItems: [BundleItem(payload: Data(), status: .valid)])
    credential.selectedConfigurationId = CredentialIssuerMetadata.Mock.sampleConfigurationId
    credential.media = try [Self.jsonMetadataMedia(CredentialIssuerMetadata.Mock.sampleData)]
    return credential
  }

  func createCredential(holding keyBinding: KeyBinding, as owner: KeyPairOwner) async throws -> UUID {
    switch owner {
    case .verifiableCredentialKeyBinding:
      let bundleItem = BundleItem(payload: Data(), keyBinding: keyBinding)
      return try await repository.create(verifiableCredential: makeVerifiableCredential(bundleItem: bundleItem)).id

    case .deferredCredentialKeyBinding:
      let credential = DeferredCredential(
        transactionId: "tx-id",
        format: formatMock,
        issuerUrl: issuerUrl,
        keyBindings: [keyBinding],
        authentication: CredentialAuthentication(accessToken: "access-token"))
      try await repository.create(deferredCredential: credential)
      return credential.id

    case .verifiableCredentialDPoPBinding:
      var credential = VerifiableCredential.Mock.sampleWithoutKeyBinding
      credential.authentication = CredentialAuthentication(
        accessToken: credential.authentication.accessToken,
        tokenType: .dpop,
        refreshToken: credential.authentication.refreshToken,
        dpopBinding: keyBinding)
      return try await repository.create(verifiableCredential: credential).id

    case .deferredCredentialDPoPBinding:
      let credential = DeferredCredential(
        transactionId: "tx-id",
        format: formatMock,
        issuerUrl: issuerUrl,
        authentication: CredentialAuthentication(accessToken: "access-token", tokenType: .dpop, dpopBinding: keyBinding))
      try await repository.create(deferredCredential: credential)
      return credential.id
    }
  }

  func makeVerifiableCredential(bundleItem: BundleItem) -> VerifiableCredential {
    VerifiableCredential(
      bundleItems: [bundleItem],
      nextPresentableBundleItemId: bundleItem.id,
      format: formatMock,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "accessToken"))
  }

  func makeVerifiableCredential(
    id: UUID = UUID(),
    issuerImage: Data = Data("issuer image".utf8),
    logoData: Data = Data("logo data".utf8),
    progressionState: VerifiableCredential.ProgressState = .accepted,
    status: CredentialStatus = .valid)
    -> VerifiableCredential
  {
    let bundleItemId = UUID()
    let bundleItem = BundleItem(id: bundleItemId, payload: Data(), status: status)
    return VerifiableCredential(
      id: id,
      progressionState: progressionState,
      bundleItems: [bundleItem],
      nextPresentableBundleItemId: bundleItemId,
      format: formatMock,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "access-token"),
      issuerDisplays: [CredentialIssuerDisplay(image: issuerImage)],
      displays: [CredentialDisplay(locale: "en-US", logoBase64: logoData)])
  }

  func makeDeferredCredential(
    transactionId: String,
    progressionState: DeferredCredential.ProgressionState)
    -> DeferredCredential
  {
    DeferredCredential(
      transactionId: transactionId,
      progressionState: progressionState,
      format: formatMock,
      issuerUrl: issuerUrl,
      authentication: CredentialAuthentication(accessToken: "accessToken"))
  }

  func makeHardwareKeyBindings(count: Int) -> [KeyBinding] {
    (0..<count).map { _ in
      KeyBinding(
        id: UUID(),
        algorithm: VaultAlgorithm.eciesEncryptionStandardVariableIVX963SHA256AESGCM.rawValue,
        bindingType: .hardware)
    }
  }

  func makeVerifiableCredential(
    id: UUID = UUID(),
    bundleItems: [BundleItem],
    nextPresentableBundleItemId: UUID? = nil,
    progressionState: VerifiableCredential.ProgressState = .accepted,
    createdAt: Date = Date(),
    refreshedAt: Date? = nil)
    -> VerifiableCredential
  {
    VerifiableCredential(
      id: id,
      createdAt: createdAt,
      refreshedAt: refreshedAt,
      progressionState: progressionState,
      bundleItems: bundleItems,
      nextPresentableBundleItemId: nextPresentableBundleItemId ?? bundleItems[0].id,
      format: formatMock,
      issuerUrl: issuerUrl,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "access-token"))
  }

  func makeDeferredCredential(keyBindings: [KeyBinding]) -> DeferredCredential {
    DeferredCredential(
      transactionId: "tx-\(UUID().uuidString)",
      format: formatMock,
      issuerUrl: issuerUrl,
      keyBindings: keyBindings,
      authentication: CredentialAuthentication(accessToken: "access-token"))
  }

  @discardableResult
  func createAndRead(deferredCredential: DeferredCredential) async throws -> DeferredCredential {
    try await repository.create(deferredCredential: deferredCredential)
    return try await storedDeferredCredential(id: deferredCredential.id)
  }

  func storedDeferredCredential(id: UUID) async throws -> DeferredCredential {
    try #require(try await repository.get(id: id) as? DeferredCredential)
  }

  func expectCredentialNotFound(id: UUID, sourceLocation: SourceLocation = #_sourceLocation) async {
    await #expect(throws: CredentialRepositoryError.notFound, sourceLocation: sourceLocation) {
      _ = try await repository.get(id: id)
    }
  }
}

// swiftlint:enable force_unwrapping
