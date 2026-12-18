import BITCore
import Foundation
import JWSETKit
import Security

// MARK: - JWK

public struct JWK: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    kty: String,
    kid: String? = nil,
    crv: String,
    x: String,
    y: String? = nil,
    alg: String? = nil,
    d: String? = nil)
  {
    self.kty = kty
    self.kid = kid
    self.crv = crv
    self.x = x
    self.y = y
    self.alg = alg
    self.d = d
  }

  public init(from secKey: SecKey, withPrivateKey: Bool = false) throws {
    do {
      let key = withPrivateKey ? secKey : secKey.publicKey
      let data = try key.exportKey(format: .jwk)
      self = try JSONDecoder().decode(Self.self, from: data)
    } catch {
      throw JWKError.invalidSecKey
    }
  }

  // MARK: Public

  public enum JWKError: String, AppError {
    case invalidSecKey = "JK000"

    public var failureReason: String? {
      switch self {
      case .invalidSecKey: "SecKey could not be converted to JWK"
      }
    }
  }

  public let crv: String
  public let x: String
  public let y: String?
  public let alg: String?
  public let kid: String?
  public let kty: String
  public let d: String?

}

extension JWK {
  public func jsonWebKey() throws -> any JSONWebKey {
    let data = try JSONEncoder().encode(self)
    return try AnyJSONWebKey.deserialize(data, format: .jwk)
  }
}
