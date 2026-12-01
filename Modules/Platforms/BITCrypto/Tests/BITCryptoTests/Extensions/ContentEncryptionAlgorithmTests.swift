import JWSETKit
import Testing
@testable import BITCrypto

@Suite(.container)
struct ContentEncryptionAlgorithmTests {

  @Test
  func init_A256GCM_success() throws {
    let encryptionAlgorithm = try JSONWebContentEncryptionAlgorithm(from: .A256GCM)
    #expect(encryptionAlgorithm == .aesEncryptionGCM256)
  }

  @Test
  func init_unknown_throws() throws {
    #expect(throws: JSONWebContentEncryptionAlgorithmError.unknownEncryptionAlgorithm) {
      try JSONWebContentEncryptionAlgorithm(from: .unknown)
    }
  }
}
