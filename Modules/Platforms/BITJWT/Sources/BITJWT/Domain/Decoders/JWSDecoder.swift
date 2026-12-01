import BITCore
import Foundation
import JWSETKit

// MARK: - JWSDecoderProtocol

public protocol JWSDecoderProtocol: Sendable {
  func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> JWS<T>
}

// MARK: - JWSDecoderError

public enum JWSDecoderError: AppError {
  case decodingFailed(Error)
  case invalidType

  // MARK: Public

  public var code: String {
    switch self {
    case .decodingFailed: "SD000"
    case .invalidType: "SD400"
    }
  }

  public var failureReason: String? {
    switch self {
    case .decodingFailed(let error): "JWS could not be decoded, reason: \(error.localizedDescription)"
    case .invalidType: "JWS header declares an invalid type"
    }
  }

  public static func == (lhs: JWSDecoderError, rhs: JWSDecoderError) -> Bool {
    switch (lhs, rhs) {
    case (.decodingFailed, .decodingFailed),
         (.invalidType, .invalidType): true
    default: false
    }
  }
}

// MARK: - JWSDecoder

public struct JWSDecoder: JWSDecoderProtocol {

  // MARK: Lifecycle

  public init(dateDecodingStrategy: JSONDecoder.DateDecodingStrategy = .secondsSince1970) {
    self.dateDecodingStrategy = dateDecodingStrategy
  }

  // MARK: Public

  public var dateDecodingStrategy: JSONDecoder.DateDecodingStrategy

  public func decode<T: JWT>(_ type: T.Type, from data: Data) throws -> JWS<T> {
    try withAppError(wrappingAs: JWSDecoderError.decodingFailed) {
      let jws = try JSONWebSignaturePlain(from: data)
      let payload: T = try decodePayload(from: jws.payload.encoded)
      let rawPayload = String(decoding: jws.payload.encoded, as: UTF8.self)
      let header = try JWSHeader(from: jws)

      #warning("To be deleted when contraction on dc+sd-jwt happens")
      if let acceptedTypes = payload.acceptedTypes {
        guard let headerType = header.type, acceptedTypes.contains(headerType) else {
          throw JWSDecoderError.invalidType
        }
      }
      return try JWS(
        payload: payload,
        rawPayload: rawPayload,
        rawJWS: String(jws),
        header: header)
    }
  }

  // MARK: Private

  private func decodePayload<T: Decodable>(from data: Data) throws -> T {
    let decoder = JSONDecoder(dateDecodingStrategy: dateDecodingStrategy)
    return try decoder.decode(T.self, from: data)
  }
}
