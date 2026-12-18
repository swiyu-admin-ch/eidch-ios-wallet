// swiftlint:disable implicitly_unwrapped_optional
import BITCore
import BITCredentialShared
import BITCrypto
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnalytics
@testable import BITBackup
@testable import BITCredential
@testable import BITTestingCore

@Suite(.container)
struct CreateBackupUseCaseTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    useCase = CreateBackupUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success() async throws {
    var credential = VerifiableCredential.Mock.sampleWithoutKeyBinding
    credential.media = [CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.jwt.rawValue, data: Data("metadata".utf8))]
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [credential]

    let url = try await useCase(recoveryKey: recoveryKey)

    let arguments = try #require(backupExportRepository.createVcsRecoveryKeyReceivedArguments)
    let vc = try #require(arguments.vcs.first)

    #expect(url == backupURL)
    #expect(arguments.recoveryKey == recoveryKey)
    #expect(arguments.vcs.count == credential.bundleItems.count)
    #expect(vc.format == credential.format.rawValue)
    #expect(credentialRepository.getAllAcceptedVerifiableCredentialsCallsCount == 1)
    #expect(backupRepository.updateLastCreatedAtCallsCount == 1)
    #expect(!backupExportRepository.deleteAtCalled)
  }

  @Test
  func callAsFunction_missingCredentialData_throws() async {
    var credential = VerifiableCredential.Mock.sampleWithoutKeyBinding
    credential.bundleItems = []
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [credential]

    await #expect(throws: BackupError.missingCredentialData) {
      try await useCase(recoveryKey: recoveryKey)
    }

    #expect(!backupExportRepository.createVcsRecoveryKeyCalled)
    #expect(!backupRepository.updateLastCreatedAtCalled)
  }

  @Test
  func callAsFunction_missingIssuerMetadata_throws() async {
    var credential = VerifiableCredential.Mock.sampleWithoutKeyBinding
    credential.media = []
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [credential]

    await #expect(throws: BackupError.missingIssuerMetadata) {
      try await useCase(recoveryKey: recoveryKey)
    }

    #expect(!backupExportRepository.createVcsRecoveryKeyCalled)
    #expect(!backupRepository.updateLastCreatedAtCalled)
  }

  @Test
  func callAsFunction_credentialRepositoryThrows_throws() async {
    credentialRepository.getAllAcceptedVerifiableCredentialsThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(recoveryKey: recoveryKey)
    }

    #expect(!backupExportRepository.createVcsRecoveryKeyCalled)
    #expect(!backupRepository.updateLastCreatedAtCalled)
  }

  @Test
  func callAsFunction_backupExportRepositoryThrows_throws() async {
    backupExportRepository.createVcsRecoveryKeyThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(recoveryKey: recoveryKey)
    }

    #expect(!backupRepository.updateLastCreatedAtCalled)
  }

  @Test
  func callAsFunction_backupRepositoryThrows_throws() async {
    backupRepository.updateLastCreatedAtThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(recoveryKey: recoveryKey)
    }

    #expect(backupExportRepository.createVcsRecoveryKeyCallsCount == 1)
    #expect(backupExportRepository.deleteAtReceivedUrl == backupURL)
  }

  @Test
  func callAsFunction_deleteFail_logs() async {
    backupRepository.updateLastCreatedAtThrowableError = TestingError.error
    backupExportRepository.deleteAtThrowableError = CocoaError(.fileWriteNoPermission)

    await #expect(throws: TestingError.error) {
      try await useCase(recoveryKey: recoveryKey)
    }

    #expect(analytics.logEventReceivedEvent as? CreateBackupUseCase.AnalyticsEvent == .failedToDeleteBackup)
  }

  // MARK: Private

  private let recoveryKey = "recovery-key"
  private let backupURL = URL(fileURLWithPath: "/backup.wbak")
  private var credentialRepository: CredentialRepositoryProtocolSpy!
  private var backupExportRepository: BackupExportRepositoryProtocolSpy!
  private var backupRepository: BackupRepositoryProtocolSpy!
  private var analytics: AnalyticsProtocolSpy!

  private var useCase: CreateBackupUseCaseProtocol!

  private mutating func registerMocks() {
    let credentialRepository = CredentialRepositoryProtocolSpy()
    let backupExportRepository = BackupExportRepositoryProtocolSpy()
    let backupRepository = BackupRepositoryProtocolSpy()
    let analytics = AnalyticsProtocolSpy()
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = []
    backupExportRepository.createVcsRecoveryKeyReturnValue = backupURL

    self.credentialRepository = credentialRepository
    self.backupExportRepository = backupExportRepository
    self.backupRepository = backupRepository
    self.analytics = analytics

    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.backupExportRepository.register { backupExportRepository }
    Container.shared.backupRepository.register { backupRepository }
    Container.shared.analytics.register { analytics }
  }
}
