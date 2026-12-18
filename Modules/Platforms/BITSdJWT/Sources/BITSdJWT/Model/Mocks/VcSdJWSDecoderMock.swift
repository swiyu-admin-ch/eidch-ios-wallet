#if DEBUG
import BITJWT
import Foundation

// swiftlint: disable force_unwrapping force_cast

// MARK: - VcSdJWSDecoderMock

final class VcSdJWSDecoderMock<U: JWT>: VcSdJWSDecoderProtocol, @unchecked Sendable {

  // MARK: Lifecycle

  init() {}

  // MARK: Internal

  var decodeFromReturnValue: SdJWS<U>?
  var decodeFromReceivedData: Data?
  var decodeFromThrowableError: Error?
  var decodeFromClosure: ((Data) throws -> SdJWS<U>)?

  func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> SdJWS<T> {
    try decodeJWS(type, from: data)
  }

  func decodeVerified<T: JWT>(_ type: T.Type, from data: Data) async throws -> SdJWS<T> {
    try decodeJWS(type, from: data)
  }

  // MARK: Private

  private func decodeJWS<T: JWT>(_ type: T.Type, from data: Data) throws -> SdJWS<T> {
    decodeFromReceivedData = data
    if let decodeFromThrowableError {
      throw decodeFromThrowableError
    }
    if let decodeFromClosure {
      return try decodeFromClosure(data) as! SdJWS<T>
    }
    return decodeFromReturnValue as! SdJWS<T>
  }
}
#endif
