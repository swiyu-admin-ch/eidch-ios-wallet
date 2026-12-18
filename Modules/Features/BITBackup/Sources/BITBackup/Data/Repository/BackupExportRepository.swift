import BITAppAuth
import BITCredentialShared
import BITCrypto
import BITSwiyuSharedKMP
import BITVault
import FactoryKit
import Foundation

struct BackupExportRepository: BackupExportRepositoryProtocol {

  // MARK: Internal

  func getJWK(for keyBinding: KeyBinding) throws -> Jwk {
    let keyPair = try retrieveKeyPair(for: keyBinding)
    return try createJWK(from: keyPair)
  }

  func create(vcs: [VC], recoveryKey: String) throws -> URL {
    let directory = FileManager
      .default
      .temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)

    let backup = Container.shared.backup((vcs, directory.path))
    do {
      let file = try backup.encrypt(recoveryKey: recoveryKey)
      return file.url
    } catch {
      throw BackupError.backupCreationFailed(error)
    }
  }

  func delete(at url: URL) throws {
    try FileManager.default.removeItem(at: url)
  }

  // MARK: Private

  @Injected(\.keyManager) private var keyManager: KeyManagerProtocol
  @Injected(\.userSession) private var userSession: Session

  private func retrieveKeyPair(for keyBinding: KeyBinding) throws -> VaultKeyPair {
    guard userSession.isLoggedIn, let context = userSession.context else {
      userSession.endSession()
      throw UserSessionError.notLoggedIn
    }
    guard
      keyBinding.bindingType == .software,
      let algorithm = VaultAlgorithm(rawValue: keyBinding.algorithm) else
    {
      throw BackupError.unsupportedKey
    }

    let query = try QueryBuilder()
      .setContext(context)
      .build()

    return try keyManager.getKeyPair(withIdentifier: keyBinding.id.uuidString, algorithm: algorithm, query: query)
  }

  private func createJWK(from keyPair: VaultKeyPair) throws -> Jwk {
    let key = try JWK(from: keyPair.privateKey, withPrivateKey: true)

    guard let d = key.d else {
      throw BackupError.unsupportedKey
    }

    return Jwk(
      crv: key.crv,
      kty: key.kty,
      d: d,
      x: key.x,
      y: key.y,
      kid: keyPair.identifier,
      alg: keyPair.algorithm.rawValue)
  }

}
