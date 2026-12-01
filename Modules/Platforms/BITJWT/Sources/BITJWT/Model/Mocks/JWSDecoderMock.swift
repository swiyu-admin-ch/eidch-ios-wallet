// swiftlint: disable force_unwrapping force_cast
#if DEBUG
import Foundation

// MARK: - JWSDecoderMock

struct JWSDecoderMock<U: JWT>: JWSDecoderProtocol, Sendable {

  var jwt: U?
  var rawPayload: String?
  var header = JWSHeader(algorithm: JWTAlgorithm.ES256)
  var expectedInput: String?
  var throwingError: Error?

  func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> JWS<T> {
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
