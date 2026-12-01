import Foundation
import JWSETKit
import Testing
@testable import BITCrypto

@Suite(.container)
struct EncryptionAlgorithmTests {

  @Test
  func encodeAndDecode_A256GCM_success() throws {
    let data = try JSONEncoder().encode(EncryptionAlgorithm.A256GCM)

    let value = try JSONDecoder().decode(EncryptionAlgorithm.self, from: data)

    #expect(value == .A256GCM)
  }

  @Test
  func decode_unknown_returnsUnknown() throws {
    let value = try JSONDecoder().decode(EncryptionAlgorithm.self, from: Data(#""A128GCM""#.utf8))

    #expect(value == .unknown)
  }

  @Test
  func encode_unknown_throws() throws {
    #expect(throws: EncryptionAlgorithmError.unknownEncryptionAlgorithm) {
      try JSONEncoder().encode(EncryptionAlgorithm.unknown)
    }
  }
}
