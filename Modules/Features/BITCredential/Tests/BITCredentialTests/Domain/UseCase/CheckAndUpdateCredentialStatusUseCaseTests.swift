// swiftlint:disable implicitly_unwrapped_optional force_try force_unwrapping

import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITTestingCore

// MARK: - CheckAndUpdateCredentialStatusUseCaseTests

@Suite(.container, .serialized)
struct CheckAndUpdateCredentialStatusUseCaseTests {

  // MARK: Lifecycle

  init() {
    registerMocks()

    useCase = CheckAndUpdateCredentialStatusUseCase()

    validator.callAsFunctionReturnValue = [credentialMock.bundleItems[0].id: .revoked]
    credentialRepository.updateStatusesCredentialIdReturnValue = unrendered(credentialMock.with(status: .revoked))
  }

  // MARK: Internal

  // MARK: Tests

  @Test
  func callAsFunctionFor_statusChanged_updatesThePresentableItem() async throws {
    let result = try await useCase(for: credentialMock)

    #expect(result == unrendered(credentialMock.with(status: .revoked)))
    #expect(validator.callAsFunctionCallsCount == 1)
    #expect(validator.callAsFunctionReceivedCredential == credentialMock)
    #expect(credentialRepository.updateStatusesCredentialIdCallsCount == 1)
    #expect(credentialRepository.updateStatusesCredentialIdReceivedArguments?.statuses == [credentialMock.bundleItems[0].id: .revoked])
    #expect(credentialRepository.updateStatusesCredentialIdReceivedArguments?.credentialId == credentialMock.id)
  }

  @Test
  func callAsFunctionFor_severalItemsChanged_savesEveryChangedItemInOneWrite() async throws {
    let credential = makeCredential(statuses: [.unknown, .unknown, .valid, .unknown])
    let ids = credential.bundleItems.map(\.id)
    validator.callAsFunctionReturnValue = [ids[0]: .revoked, ids[1]: .suspended, ids[2]: .valid, ids[3]: .unknown]
    credentialRepository.updateStatusesCredentialIdReturnValue = credential

    _ = try await useCase(for: credential)

    #expect(credentialRepository.updateStatusesCredentialIdCallsCount == 1)
    #expect(credentialRepository.updateStatusesCredentialIdReceivedArguments?.statuses == [ids[0]: .revoked, ids[1]: .suspended])
  }

  @Test
  func callAsFunctionFor_failedCheck_neverOverwritesTheStoredStates() async throws {
    let credential = makeCredential(statuses: [.revoked, .valid, .suspended])
    validator.callAsFunctionReturnValue = Dictionary(uniqueKeysWithValues: credential.bundleItems.map { ($0.id, CredentialStatus.unknown) })

    let result = try await useCase(for: credential)

    #expect(result == credential)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
  }

  @Test
  func callAsFunctionFor_expiredWhileTheStoredDatesAreNot_recordsTheExpiry() async throws {
    let validUntil = Date(timeIntervalSince1970: 1_700_000_000)
    validator.callAsFunctionReturnValue = [credentialMock.bundleItems[0].id: .expired]
    validator.validUntilOfReturnValue = validUntil
    var expired = credentialMock
    expired.validUntil = validUntil
    credentialRepository.recordExpiryAtBundleItemIdCredentialIdReturnValue = unrendered(expired)

    let result = try await useCase(for: credentialMock)

    #expect(result == unrendered(expired))
    #expect(credentialRepository.recordExpiryAtBundleItemIdCredentialIdReceivedArguments?.validUntil == validUntil)
    #expect(credentialRepository.recordExpiryAtBundleItemIdCredentialIdReceivedArguments?.bundleItemId == credentialMock.bundleItems[0].id)
    #expect(credentialRepository.recordExpiryAtBundleItemIdCredentialIdReceivedArguments?.credentialId == credentialMock.id)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
  }

  @Test
  func callAsFunctionFor_expiredWithAnotherItemRevoked_recordsTheExpiryAndSavesTheOtherStatus() async throws {
    let credential = makeCredential(statuses: [.valid, .valid])
    let ids = credential.bundleItems.map(\.id)
    validator.callAsFunctionReturnValue = [ids[0]: .expired, ids[1]: .revoked]
    validator.validUntilOfReturnValue = Date(timeIntervalSince1970: 1_700_000_000)
    var expired = credential
    expired.bundleItems[0].status = .expired
    credentialRepository.recordExpiryAtBundleItemIdCredentialIdReturnValue = expired
    var saved = expired
    saved.bundleItems[1].status = .revoked
    credentialRepository.updateStatusesCredentialIdReturnValue = saved

    let result = try await useCase(for: credential)

    #expect(result == saved)
    #expect(credentialRepository.recordExpiryAtBundleItemIdCredentialIdReceivedArguments?.bundleItemId == ids[0])
    #expect(credentialRepository.updateStatusesCredentialIdReceivedArguments?.statuses == [ids[1]: .revoked])
  }

  @Test
  func callAsFunctionFor_expiredAndAlreadyReadAsExpired_recordsNothing() async throws {
    var expiredCredential = credentialMock
    expiredCredential.bundleItems[0].status = .expired
    validator.callAsFunctionReturnValue = [expiredCredential.bundleItems[0].id: .expired]

    let result = try await useCase(for: expiredCredential)

    #expect(result == expiredCredential)
    #expect(validator.validUntilOfCalled == false)
    #expect(credentialRepository.recordExpiryAtBundleItemIdCredentialIdCalled == false)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
  }

  @Test
  func callAsFunctionFor_statusCheckFails_stillReleasesOlderBatchKeys() async {
    validator.callAsFunctionThrowableError = TestingError.error

    _ = try? await useCase(for: credentialMock)

    #expect(credentialRepository.releaseOlderBatchKeysCredentialIdCallsCount == 1)
    #expect(credentialRepository.releaseOlderBatchKeysCredentialIdReceivedCredentialId == credentialMock.id)
  }

  @Test
  func callAsFunctionFor_releaseFails_stillUpdatesTheStatus() async throws {
    credentialRepository.releaseOlderBatchKeysCredentialIdThrowableError = TestingError.error

    let result = try await useCase(for: credentialMock)

    #expect(result.status == .revoked)
    #expect(credentialRepository.updateStatusesCredentialIdCallsCount == 1)
  }

  @Test
  func callAsFunctionFor_sameStatus_doesNotUpdateCredential() async throws {
    validator.callAsFunctionReturnValue = [credentialMock.bundleItems[0].id: .valid]

    let result = try await useCase(for: credentialMock)

    #expect(result == credentialMock)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
  }

  @Test
  func callAsFunctionFor_unknownStatus_doesNotUpdateCredential() async throws {
    validator.callAsFunctionReturnValue = [credentialMock.bundleItems[0].id: .unknown]

    let result = try await useCase(for: credentialMock)

    #expect(result == credentialMock)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
  }

  @Test(arguments: [CredentialStatus.unsupported, .notYetValid, .businessExpired])
  func callAsFunctionFor_statusWithoutStoredState_writesNothing(status: CredentialStatus) async throws {
    validator.callAsFunctionReturnValue = [credentialMock.bundleItems[0].id: status]

    let result = try await useCase(for: credentialMock)

    #expect(result == credentialMock)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
    #expect(credentialRepository.recordExpiryAtBundleItemIdCredentialIdCalled == false)
  }

  @Test
  func callAsFunctionFor_statusChanged_returnsTheStoredCredentialWithoutRendering() async throws {
    let result = try await useCase(for: credentialMock)

    #expect(!credentialMock.displays.isEmpty && !credentialMock.clusters.isEmpty)
    #expect(result.displays.isEmpty)
    #expect(result.issuerDisplays.isEmpty)
    #expect(result.clusters.isEmpty)
    #expect(credentialRepository.getIdCalled == false)
  }

  @Test
  func callAsFunctionFor_noStatuses_keepsTheCredential() async throws {
    validator.callAsFunctionReturnValue = [:]

    let result = try await useCase(for: credentialMock)

    #expect(result == credentialMock)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
  }

  @Test
  func callAsFunctionFor_repositoryThrows_rethrowsError() async {
    credentialRepository.updateStatusesCredentialIdThrowableError = TestingError.error

    await #expect(throws: TestingError.self) {
      _ = try await useCase(for: credentialMock)
    }
  }

  @Test
  func executeBatch_allSucceed_returnsUpdatedCredentials() async throws {
    validator.callAsFunctionClosure = { credential in
      [credential.bundleItems[0].id: credential.id == credentialMock.id ? .revoked : .valid]
    }
    credentialRepository.updateStatusesCredentialIdClosure = { statuses, credentialId in
      var updated = credentialId == credentialMock.id ? credentialMock : credential1Mock
      updated.bundleItems[0].status = statuses[updated.bundleItems[0].id] ?? .unknown
      return updated
    }

    let result = try await useCase([credentialMock, credential1Mock])

    #expect(validator.callAsFunctionCallsCount == 2)
    #expect(result.count == 2)
    #expect(result[0].id == credentialMock.id)
    #expect(result[0].bundleItems.first?.status == .revoked)
    #expect(result[1].id == credential1Mock.id)
    #expect(result[1].bundleItems.first?.status == .valid)
  }

  @Test
  func executeBatch_mixedSuccessAndFailure_returnsCorrectCredentials() async throws {
    validator.callAsFunctionClosure = { credential in
      switch credential.id {
      case credentialMock.id:
        return [credential.bundleItems[0].id: .revoked]
      case credential1Mock.id:
        throw TestingError.error
      default:
        return [credential.bundleItems[0].id: .suspended]
      }
    }
    credentialRepository.updateStatusesCredentialIdClosure = { statuses, credentialId in
      var updated = [credentialMock, credential1Mock, credential2Mock].first { $0.id == credentialId }!
      updated.bundleItems[0].status = statuses[updated.bundleItems[0].id] ?? .unknown
      return updated
    }

    let result = try await useCase([credentialMock, credential1Mock, credential2Mock])

    #expect(result.count == 3)
    #expect(credentialRepository.updateStatusesCredentialIdCallsCount == 2)

    #expect(result[0].id == credentialMock.id)
    #expect(result[0].bundleItems.first?.status == .revoked)
    #expect(result[1] == credential1Mock)
    #expect(result[2].id == credential2Mock.id)
    #expect(result[2].bundleItems.first?.status == .suspended)
  }

  @Test
  func executeBatch_allFail_returnsOriginalCredentials() async throws {
    validator.callAsFunctionThrowableError = TestingError.error

    let result = try await useCase([credentialMock, credential1Mock])

    #expect(result.count == 2)
    #expect(result[0] == credentialMock)
    #expect(result[1] == credential1Mock)
    #expect(credentialRepository.updateStatusesCredentialIdCalled == false)
  }

  // MARK: Private

  private let credentialMock = VerifiableCredential.Mock.sample
  private let credential1Mock = VerifiableCredential.Mock.diploma
  private let credential2Mock = VerifiableCredential.Mock.displaysThemed

  private var useCase: CheckAndUpdateCredentialStatusUseCase!

  private var validator: CredentialStatusValidatorProtocolSpy!
  private var credentialRepository: CredentialRepositoryProtocolSpy!

  private func makeCredential(statuses: [CredentialStatus]) -> VerifiableCredential {
    var credential = credentialMock
    credential.bundleItems = statuses.enumerated().map { index, status in BundleItem(payload: Data("item-\(index)".utf8), status: status) }
    credential.nextPresentableBundleItemId = credential.bundleItems.first?.id
    return credential
  }

  private func unrendered(_ credential: VerifiableCredential) -> VerifiableCredential {
    var unrendered = credential
    unrendered.displays = []
    unrendered.issuerDisplays = []
    unrendered.clusters = []
    return unrendered
  }

  private mutating func registerMocks() {
    let validator = CredentialStatusValidatorProtocolSpy()
    let credentialRepository = CredentialRepositoryProtocolSpy()

    self.validator = validator
    self.credentialRepository = credentialRepository

    Container.shared.credentialStatusValidator.register { validator }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.maxConcurrentStatusChecks.register { 1 }
  }
}

extension VerifiableCredential {
  fileprivate func with(status: CredentialStatus) -> VerifiableCredential {
    var credential = self
    credential.bundleItems[0].status = status
    return credential
  }
}
