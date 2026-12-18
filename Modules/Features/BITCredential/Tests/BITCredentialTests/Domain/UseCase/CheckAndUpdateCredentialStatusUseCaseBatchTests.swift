// swiftlint:disable force_unwrapping

import BITEntities
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITTestingCore
@testable import BITVault

// MARK: - CheckAndUpdateCredentialStatusUseCaseBatchTests

@Suite(.container, .serialized)
struct CheckAndUpdateCredentialStatusUseCaseBatchTests {

  // MARK: Lifecycle

  init() {
    Container.shared.configureInMemoryDataStore()

    let keyManagerSpy = KeyManagerProtocolSpy()
    let validator = CredentialStatusValidatorProtocolSpy()
    let repository = CredentialRepository()
    Container.shared.keyManager.register { keyManagerSpy }
    Container.shared.credentialStatusValidator.register { validator }
    Container.shared.credentialRepository.register { repository }

    self.validator = validator
    self.repository = repository
    presentationRepository = PresentationRepository()
    useCase = CheckAndUpdateCredentialStatusUseCase()
  }

  // MARK: Internal

  @Test
  func nineRevokedAndOneValid_picksTheValidItem() async throws {
    let credential = try await createCredential(itemCount: 10)
    let statuses = statuses(of: credential, [.revoked, .revoked, .revoked, .revoked, .revoked, .revoked, .revoked, .valid, .revoked, .revoked])

    let result = try await check(credential, returning: statuses)

    #expect(result.presentableBundleItem?.id == credential.bundleItems[7].id)
    #expect(result.status == .valid)
  }

  @Test
  func revokedSuspendedAndOneValid_picksTheValidItem() async throws {
    let credential = try await createCredential(itemCount: 10)
    let statuses = statuses(of: credential, [.revoked, .suspended, .revoked, .revoked, .suspended, .revoked, .revoked, .revoked, .valid, .revoked])

    let result = try await check(credential, returning: statuses)

    #expect(result.presentableBundleItem?.id == credential.bundleItems[8].id)
    #expect(result.status == .valid)
  }

  @Test
  func revokedAndTwoSuspendedWithoutValid_picksTheLeastPresentedSuspendedItem() async throws {
    let credential = try await createCredential(itemCount: 10)
    try await present(credential.bundleItems[2].id)
    let statuses = statuses(of: credential, [.revoked, .revoked, .suspended, .revoked, .revoked, .revoked, .suspended, .revoked, .revoked, .revoked])

    let result = try await check(credential, returning: statuses)

    #expect(result.presentableBundleItem?.id == credential.bundleItems[6].id)
    #expect(result.status == .suspended)
  }

  @Test
  func allRevoked_showsTheCredentialRevokedAndNotPresentable() async throws {
    let credential = try await createCredential(itemCount: 10)

    let result = try await check(credential, returning: statuses(of: credential, Array(repeating: .revoked, count: 10)))

    #expect(result.status == .revoked)
    #expect(result.isRevoked)
    #expect(result.presentableBundleItem?.status == .revoked)
    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.bundleItems.allSatisfy { $0.status == .revoked })
  }

  @Test
  func severalValid_picksTheLeastPresentedValidItem() async throws {
    let credential = try await createCredential(itemCount: 10)
    try await present(credential.bundleItems[1].id)
    try await present(credential.bundleItems[1].id)
    try await present(credential.bundleItems[3].id)
    let statuses = statuses(of: credential, [.revoked, .valid, .revoked, .valid, .revoked, .valid, .revoked, .revoked, .revoked, .revoked])

    let result = try await check(credential, returning: statuses)

    #expect(result.presentableBundleItem?.id == credential.bundleItems[5].id)
    #expect(result.status == .valid)
  }

  @Test
  func failedCheckAfterAMixedBatch_keepsTheStoredStatesAndTheValidItemSelected() async throws {
    let credential = try await createCredential(itemCount: 10)
    let checked = try await check(credential, returning: statuses(of: credential, [.revoked, .revoked, .valid] + Array(repeating: .revoked, count: 7)))

    let result = try await check(checked, returning: statuses(of: credential, Array(repeating: .unknown, count: 10)))

    #expect(result.presentableBundleItem?.id == credential.bundleItems[2].id)
    #expect(result.status == .valid)
    let stored = try #require(try await repository.get(id: credential.id) as? VerifiableCredential)
    #expect(stored.bundleItems.map(\.status) == [.revoked, .revoked, .valid] + Array(repeating: .revoked, count: 7))
  }

  // MARK: Private

  private let validator: CredentialStatusValidatorProtocolSpy
  private let repository: CredentialRepositoryProtocol
  private let useCase: CheckAndUpdateCredentialStatusUseCase
  private let presentationRepository: PresentationRepositoryProtocol

  private func present(_ bundleItemId: UUID) async throws {
    try await presentationRepository.countPresentation(of: [bundleItemId])
  }

  private func createCredential(itemCount: Int) async throws -> VerifiableCredential {
    let bundleItems = (0..<itemCount).map { BundleItem(payload: Data("item-\($0)".utf8), status: .unknown) }
    return try await repository.create(verifiableCredential: VerifiableCredential(
      progressionState: .accepted,
      bundleItems: bundleItems,
      nextPresentableBundleItemId: bundleItems[0].id,
      format: .vcSdJwt,
      issuerUrl: URL(string: "https://issuer.domain.ch")!,
      issuer: "issuer",
      authentication: CredentialAuthentication(accessToken: "access-token")))
  }

  private func statuses(of credential: VerifiableCredential, _ statuses: [CredentialStatus]) -> [UUID: CredentialStatus] {
    Dictionary(uniqueKeysWithValues: zip(credential.bundleItems.map(\.id), statuses))
  }

  private func check(_ credential: VerifiableCredential, returning statuses: [UUID: CredentialStatus]) async throws -> VerifiableCredential {
    validator.callAsFunctionReturnValue = statuses
    return try await useCase(for: credential)
  }
}
