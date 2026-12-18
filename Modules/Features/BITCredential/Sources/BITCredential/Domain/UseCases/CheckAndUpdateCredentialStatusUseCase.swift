import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITOpenID
import BITSdJWT
import FactoryKit
import Foundation
import Spyable

// MARK: - CheckAndUpdateCredentialStatusUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol CheckAndUpdateCredentialStatusUseCaseProtocol: Sendable {
  @discardableResult
  func callAsFunction(_ credentials: [VerifiableCredential]) async throws -> [VerifiableCredential]
  func callAsFunction(for credential: VerifiableCredential) async throws -> VerifiableCredential
}

// MARK: - CheckAndUpdateCredentialStatusUseCase

struct CheckAndUpdateCredentialStatusUseCase: CheckAndUpdateCredentialStatusUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(_ credentials: [VerifiableCredential]) async throws -> [VerifiableCredential] {
    let results = await credentials.concurrentMapLimited(maxConcurrentTasks: maxConcurrentStatusChecks) {
      try await callAsFunction(for: $0)
    }
    return zip(credentials, results).map { credential, result in
      switch result {
      case .success(let updatedCredential):
        updatedCredential
      case .failure:
        credential
      }
    }
  }

  func callAsFunction(for credential: VerifiableCredential) async throws -> VerifiableCredential {
    try? await credentialRepository.releaseOlderBatchKeys(credentialId: credential.id)
    let statuses = try await credentialStatusValidator(credential)
    var checkedCredential = credential
    if let displayBundleItem = credential.displayBundleItem, statuses[displayBundleItem.id] == .expired, displayBundleItem.status != .expired {
      checkedCredential = try await recordExpiry(of: credential, bundleItemId: displayBundleItem.id)
    }
    return try await updateStatuses(of: checkedCredential, to: statuses)
  }

  // MARK: Private

  @Injected(\.credentialStatusValidator) private var credentialStatusValidator
  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.maxConcurrentStatusChecks) private var maxConcurrentStatusChecks

  private func recordExpiry(of credential: VerifiableCredential, bundleItemId: UUID) async throws -> VerifiableCredential {
    guard let validUntil = try await credentialStatusValidator.validUntil(of: credential) else {
      return credential
    }

    return try await credentialRepository.recordExpiry(at: validUntil, bundleItemId: bundleItemId, credentialId: credential.id)
  }

  private func updateStatuses(
    of credential: VerifiableCredential,
    to statuses: [UUID: CredentialStatus]) async throws
    -> VerifiableCredential
  {
    let changedStatuses = statuses.filter { bundleItemId, status in
      CredentialRules.statusListState(for: status) != nil && credential.bundleItems.first { $0.id == bundleItemId }?.status != status
    }
    guard !changedStatuses.isEmpty else {
      return credential
    }

    return try await credentialRepository.updateStatuses(changedStatuses, credentialId: credential.id)
  }
}
