import BITCore
import BITCrypto
import FactoryKit
import Foundation
import JWSETKit
import Spyable

// MARK: - JWSSignatureValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol JWSSignatureValidatorProtocol: Sendable {
  func validate(_ rawJWS: String) async throws
  func validate(_ rawJWS: String, with jwk: BITCrypto.JWK) throws
  func validate(_ detachedJWS: DetachedJWS, payload: Data) async throws
}

// MARK: - JWSSignatureValidatorError

public enum JWSSignatureValidatorError: AppError {
  case cannotResolveDid(_ error: Error)
  case invalidJWS
  case invalidSignature

  // MARK: Public

  public var code: String {
    switch self {
    case .cannotResolveDid: "JW000"
    case .invalidJWS: "JW401"
    case .invalidSignature: "JW400"
    }
  }

  public var failureReason: String? {
    switch self {
    case .cannotResolveDid(let error): "DID cannot be resolved, reason: \(error.localizedDescription)"
    case .invalidJWS: "JWS could not be parsed"
    case .invalidSignature: "JWS signature did not pass validation"
    }
  }
}

// MARK: - JWSSignatureValidator

struct JWSSignatureValidator: JWSSignatureValidatorProtocol {

  // MARK: Internal

  func validate(_ rawJWS: String) async throws {
    guard let jws = try? JSONWebSignaturePlain(from: rawJWS) else {
      throw JWSSignatureValidatorError.invalidJWS
    }
    let jwk = try await getJWK(from: jws.header.keyId)
    guard isSignatureValid(of: jws, jwk: jwk) else {
      throw JWSSignatureValidatorError.invalidSignature
    }
  }

  func validate(_ rawJWS: String, with jwk: BITCrypto.JWK) throws {
    guard let jws = try? JSONWebSignaturePlain(from: rawJWS) else {
      throw JWSSignatureValidatorError.invalidJWS
    }
    guard isSignatureValid(of: jws, jwk: jwk) else {
      throw JWSSignatureValidatorError.invalidSignature
    }
  }

  func validate(_ detachedJWS: DetachedJWS, payload: Data) async throws {
    let jwk = try await getJWK(from: detachedJWS.header.keyIdentifier)
    guard validateSignature(for: detachedJWS, over: payload, jwk: jwk) else {
      throw JWSSignatureValidatorError.invalidSignature
    }
  }

  // MARK: Private

  @Injected(\.didResolverHelper) private var didResolverHelper: DidResolverHelperProtocol

  private func getJWK(from kid: String?) async throws -> BITCrypto.JWK {
    do {
      return try await didResolverHelper.getJWK(from: kid)
    } catch {
      throw JWSSignatureValidatorError.cannotResolveDid(error)
    }
  }

  private func validateSignature(for detachedJWS: DetachedJWS, over payload: Data, jwk: BITCrypto.JWK) -> Bool {
    guard
      var signedJws = try? JSONWebSignaturePlain(from: detachedJWS.rawJWS),
      let detachedPayload = try? ProtectedDataWebContainer(encoded: payload)
    else {
      return false
    }
    signedJws.payload = detachedPayload
    return isSignatureValid(of: signedJws, jwk: jwk)
  }

  private func isSignatureValid(of jws: JSONWebSignaturePlain, jwk: BITCrypto.JWK) -> Bool {
    do {
      guard let validatingKey = try jwk.jsonWebKey() as? any JSONWebValidatingKey else {
        return false
      }
      try jws.verifySignature(using: [validatingKey])
      return true
    } catch {
      return false
    }
  }
}

// MARK: - JWSSignatureValidatorError + Equatable

extension JWSSignatureValidatorError: Equatable {
  public static func == (lhs: JWSSignatureValidatorError, rhs: JWSSignatureValidatorError) -> Bool {
    switch (lhs, rhs) {
    case (.cannotResolveDid, .cannotResolveDid):
      true
    case (.invalidJWS, .invalidJWS):
      true
    case (.invalidSignature, .invalidSignature):
      true
    default:
      false
    }
  }
}
