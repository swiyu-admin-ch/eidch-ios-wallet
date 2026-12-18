import BITCredentialShared
import BITSwiyuSharedKMP
import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol BackupExportRepositoryProtocol: Sendable {
  func getJWK(for binding: KeyBinding) throws -> Jwk
  func create(vcs: [VC], recoveryKey: String) throws -> URL
  func delete(at url: URL) throws
}
