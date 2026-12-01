import CryptoKit
import Foundation
import Spyable

// MARK: - Decryptable

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol Decryptable: Sendable {
  func decrypt(_ data: Data, withSymmetricKey key: SymmetricKey, additionalAuthenticatedData: Data?) throws -> Data
}

// MARK: - AESDecrypter

struct AESDecrypter: Decryptable {

  func decrypt(_ data: Data, withSymmetricKey key: SymmetricKey, additionalAuthenticatedData: Data?) throws -> Data {
    let sealedBox = try AES.GCM.SealedBox(combined: data)

    if let additionalAuthenticatedData {
      return try AES.GCM.open(sealedBox, using: key, authenticating: additionalAuthenticatedData)
    }

    return try AES.GCM.open(sealedBox, using: key)
  }
}
