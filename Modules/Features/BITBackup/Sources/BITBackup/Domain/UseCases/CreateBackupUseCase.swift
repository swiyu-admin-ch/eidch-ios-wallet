import BITAnalytics
import BITCredential
import BITCredentialShared
import BITCrypto
import BITSwiyuSharedKMP
import FactoryKit
import Foundation
import Spyable

// MARK: - CreateBackupUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol CreateBackupUseCaseProtocol: Sendable {
  func callAsFunction(recoveryKey: String) async throws -> URL
}

// MARK: - CreateBackupUseCase

struct CreateBackupUseCase: CreateBackupUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(recoveryKey: String) async throws -> URL {
    let vcs = try await getBackupCredentials()
    let url = try backupExportRepository.create(vcs: vcs, recoveryKey: recoveryKey)

    do {
      try backupRepository.updateLastCreatedAt()
      return url
    } catch {
      deleteBackup(at: url)
      throw error
    }
  }

  // MARK: Private

  @Injected(\.credentialRepository) private var credentialRepository
  @Injected(\.backupExportRepository) private var backupExportRepository
  @Injected(\.backupRepository) private var backupRepository
  @Injected(\.analytics) private var analytics: AnalyticsProtocol

  private func deleteBackup(at url: URL) {
    do {
      try backupExportRepository.delete(at: url)
    } catch {
      analytics.log(event: AnalyticsEvent.failedToDeleteBackup)
    }
  }

  private func getBackupCredentials() async throws -> [VC] {
    let credentials = try await credentialRepository.getAllAcceptedVerifiableCredentials()
    return try credentials.map { try createVC(from: $0) }
  }

  private func createVC(from credential: VerifiableCredential) throws -> VC {
    guard let first = credential.bundleItems.first else {
      throw BackupError.missingCredentialData
    }
    let isHardwareBound = credential.keyBindings.contains { $0.bindingType == .hardware }
    let bundleItems = isHardwareBound ? [credential.presentableBundleItem ?? first] : credential.bundleItems

    let credentials = try createCredentials(for: credential, bundleItems: bundleItems)

    let (refreshToken, dpopJwk) = try (isHardwareBound ? (nil, nil) : getAuthentication(for: credential))

    return VC(
      format: credential.format.rawValue,
      credentials: credentials,
      refreshToken: refreshToken,
      dpopJwk: dpopJwk)
  }

  private func createCredentials(for credential: VerifiableCredential, bundleItems: [BundleItem]) throws -> [BITSwiyuSharedKMP.Credential] {
    let schema = media(.jsonSchema, of: credential)
    guard let issuerMetadata = media(.issuerMetadata, of: credential) else {
      throw BackupError.missingIssuerMetadata
    }
    let ocaBundle = media(.ocaBundle, of: credential)?.base64URLEncodedString()

    return try bundleItems.map { item in
      let rawCredential = String(decoding: item.payload, as: UTF8.self)

      return try BITSwiyuSharedKMP.Credential(
        rawCredential: rawCredential,
        jwks: getJWKs(for: item),
        jsonSchema: schema?.base64URLEncodedString(),
        issuerMetadata: issuerMetadata.base64URLEncodedString(),
        ocaBundle: ocaBundle)
    }
  }

  private func media(_ kind: CredentialMedia.Kind, of credential: VerifiableCredential) -> Data? {
    credential.media.first { $0.kind == kind }?.data
  }

  private func getJWKs(for bundleItem: BundleItem) throws -> [Jwk]? {
    if let binding = bundleItem.keyBinding, binding.bindingType == .software {
      try [backupExportRepository.getJWK(for: binding)]
    } else {
      nil
    }
  }

  private func getAuthentication(for credential: VerifiableCredential) throws -> (refreshToken: String?, dpopJwk: Jwk?) {
    let refreshToken = credential.authentication.refreshToken
    var dpopJwk: Jwk?
    if refreshToken != nil, let binding = credential.authentication.dpopBinding {
      dpopJwk = try backupExportRepository.getJWK(for: binding)
    }
    return (refreshToken, dpopJwk)
  }
}

// MARK: CreateBackupUseCase.AnalyticsEvent

extension CreateBackupUseCase {
  enum AnalyticsEvent: AnalyticsEventProtocol {
    case failedToDeleteBackup
  }
}
