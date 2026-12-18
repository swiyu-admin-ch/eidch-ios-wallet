// swiftlint: disable force_unwrapping force_cast
#if DEBUG
import Foundation

// MARK: - JWSDecoderMock

final class JWSDecoderMock<U: JWT>: JWSDecoderProtocol, @unchecked Sendable {

  // MARK: Lifecycle

  init(
    jwt: U? = nil,
    rawPayload: String? = nil,
    header: JWSHeader = JWSHeader(algorithm: JWTAlgorithm.ES256),
    expectedInput: String? = nil,
    throwingError: Error? = nil)
  {
    self.jwt = jwt
    self.rawPayload = rawPayload
    self.header = header
    self.expectedInput = expectedInput
    self.throwingError = throwingError
  }

  // MARK: Internal

  var jwt: U?
  var rawPayload: String?
  var header: JWSHeader
  var expectedInput: String?
  var throwingError: Error?
  private(set) var decodeCallsCount = 0
  private(set) var decodeVerifiedCallsCount = 0

  func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> JWS<T> {
    decodeCallsCount += 1
    return try decodeJWS(type, from: data)
  }

  func decodeVerified<T: JWT>(_ type: T.Type, from data: Data) async throws -> JWS<T> {
    decodeVerifiedCallsCount += 1
    return try decodeJWS(type, from: data)
  }

  // MARK: Private

  private func decodeJWS<T: JWT>(_ type: T.Type, from data: Data) throws -> JWS<T> {
    if let throwingError {
      throw throwingError
    }
    let rawString = String(data: data, encoding: .utf8)!
    if let input = expectedInput, input != rawString {
      fatalError("Unexpected input: \(rawString), expected: \(input)")
    }
    let jws = JWS(payload: jwt!, rawPayload: rawPayload ?? "rawPayload", rawJWS: rawString, header: header)
    return jws as! JWS<T>
  }
}

#endif
