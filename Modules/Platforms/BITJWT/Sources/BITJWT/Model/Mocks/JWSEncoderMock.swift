// swiftlint: disable force_unwrapping force_cast
#if DEBUG
import Foundation
@testable import BITVault

// MARK: - JWSEncoderMock

final class JWSEncoderMock<U: JWT>: JWSEncoderProtocol, @unchecked Sendable {

  var encodeUsingReturnValue: Data?
  var receivedKeyPair: VaultKeyPair?
  var receivedValue: U?
  var receivedAdditionalHeaderParameters = [String: Any]()
  var encodeUsingThrowableError: Error?
  var encodeReturnValue: JWS<U>?

  func encode(_ value: some JWT, using keyPair: VaultKeyPair, additionalHeaderParameters: [String: Any]) throws -> Data {
    if let encodeUsingThrowableError {
      throw encodeUsingThrowableError
    }
    receivedKeyPair = keyPair
    receivedValue = value as? U
    receivedAdditionalHeaderParameters = additionalHeaderParameters
    return encodeUsingReturnValue!
  }

  func encode<T: JWT>(_ value: T, keyPair: VaultKeyPair, additionalHeaderParameters: [String: Any]) throws -> JWS<T> {
    if let encodeUsingThrowableError {
      throw encodeUsingThrowableError
    }
    receivedKeyPair = keyPair
    receivedValue = value as? U
    receivedAdditionalHeaderParameters = additionalHeaderParameters
    return encodeReturnValue! as! JWS<T>
  }
}

#endif
