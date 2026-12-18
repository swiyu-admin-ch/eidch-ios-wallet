// swiftlint:disable implicitly_unwrapped_optional
import BITCredentialShared
import BITCrypto
import BITSwiyuSharedKMP
import FactoryKit
import FactoryTesting
import Foundation
import LocalAuthentication
import Testing
@testable import BITAppAuth
@testable import BITBackup
@testable import BITTestingCore
@testable import BITVault

@MainActor
@Suite(.container)
struct BackupExportRepositoryTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    success()
    repository = BackupExportRepository()
  }

  // MARK: Internal

  @Test
  func getJWK_softwareKey_success() throws {
    let binding = KeyBinding(id: UUID(), algorithm: keyPair.algorithm.rawValue, bindingType: .software)
    let expectedKey = try JWK(from: keyPair.privateKey, withPrivateKey: true)

    let key = try repository.getJWK(for: binding)

    #expect(key.d == expectedKey.d)
    #expect(key.x == expectedKey.x)
    #expect(key.y == expectedKey.y)
    #expect(key.kid == keyPair.identifier)
    #expect(key.alg == keyPair.algorithm.rawValue)
  }

  @Test
  func getJWK_hardwareKey_throws() {
    let binding = KeyBinding(id: UUID(), algorithm: keyPair.algorithm.rawValue, bindingType: .hardware)

    #expect(throws: BackupError.unsupportedKey) {
      try repository.getJWK(for: binding)
    }

    #expect(!keyManager.getKeyPairWithIdentifierAlgorithmQueryCalled)
  }

  @Test
  func getJWK_keyManagerThrows_throws() {
    keyManager.getKeyPairWithIdentifierAlgorithmQueryThrowableError = TestingError.error
    let binding = KeyBinding(id: UUID(), algorithm: keyPair.algorithm.rawValue, bindingType: .software)

    #expect(throws: TestingError.error) {
      try repository.getJWK(for: binding)
    }
  }

  @Test
  func create_success() throws {
    Container.shared.backup.register { arguments in
      let directory = URL(fileURLWithPath: arguments.directory, isDirectory: true)
      #expect(UUID(uuidString: directory.lastPathComponent) != nil)
      #expect(arguments.vcs == vcs)
      return backup
    }

    let url = try repository.create(vcs: vcs, recoveryKey: recoveryKey)

    #expect(backup.encryptRecoveryKeyReceivedInvocations == [recoveryKey])
    #expect(url == file.url)
  }

  @Test
  func create_invalidRecoveryKey_throwsBackupCreationFailed() {
    #expect {
      try repository.create(vcs: [], recoveryKey: "invalid recovery key")
    } throws: { error in
      guard case BackupError.backupCreationFailed = error else { return false }
      return true
    }
  }

  @Test
  func delete_removesBackupFile() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appendingPathComponent("backup.wbak")
    try Data("backup".utf8).write(to: url)

    try repository.delete(at: url)

    #expect(!FileManager.default.fileExists(atPath: url.path))
  }

  @Test
  func delete_missingBackupFile_throws() {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).wbak")

    #expect { try repository.delete(at: url) } throws: { error in
      let error = error as NSError
      return error.code == NSFileNoSuchFileError
    }
  }

  // MARK: Private

  private let vcs = [
    VC(format: "dc+sd-jwt", credentials: [], refreshToken: nil, dpopJwk: nil),
    VC(format: "vc+sd-jwt", credentials: [], refreshToken: nil, dpopJwk: nil),
  ]
  private let recoveryKey = "test-recovery-key"
  private let file = PlatformFile(url: URL(fileURLWithPath: "/backup.wbak"))
  private var backup: BackupEncryptingSpy!
  private let keyPair = VaultKeyPair.Mock.ES256WithoutOptions
  private var keyManager: KeyManagerProtocolSpy!
  private var userSession: SessionSpy!
  private var repository: BackupExportRepositoryProtocol!

  private mutating func registerMocks() {
    let backup = BackupEncryptingSpy()
    let keyManager = KeyManagerProtocolSpy()
    let userSession = SessionSpy()

    Container.shared.keyManager.register { keyManager }
    Container.shared.userSession.register { userSession }

    self.backup = backup
    self.keyManager = keyManager
    self.userSession = userSession
  }

  private mutating func success() {
    keyManager.getKeyPairWithIdentifierAlgorithmQueryReturnValue = keyPair
    backup.encryptRecoveryKeyReturnValue = file
    userSession.isLoggedIn = true
    userSession.context = LAContext()
  }

}
