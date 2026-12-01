import BITCore
import BITCrypto
import DidResolver
import FactoryKit
import Foundation
import Spyable

// MARK: - DidResolverHelperProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DidResolverHelperProtocol: Sendable {
  func getDid(from kid: String?) throws -> String
  func getJWK(from kid: String?) async throws -> JWK
  func getURL(from did: String) throws -> URL
}

// MARK: - DidResolverHelperError

enum DidResolverHelperError: String, AppError {
  case invalidKeyIdentifier = "DR000"
  case jwkError = "DR300"
  case invalidDidUrl = "DR301"
  case didDocumentDeactivated = "DR400"

  var failureReason: String? {
    switch self {
    case .invalidKeyIdentifier: "Received key identifier (kid) is null"
    case .jwkError: "Could not decode JWK from DID document"
    case .invalidDidUrl: "DID resolves to an invalid URL"
    case .didDocumentDeactivated: "DID document is deactivated"
    }
  }
}

// MARK: - DidResolverHelper

struct DidResolverHelper: DidResolverHelperProtocol {

  // MARK: Internal

  func getDid(from kid: String?) throws -> String {
    guard let kid else { throw DidResolverHelperError.invalidKeyIdentifier }
    return try getDidFromAbsoluteKid(absoluteKid: kid).asString()
  }

  func getJWK(from kid: String?) async throws -> JWK {
    guard let kid else { throw DidResolverHelperError.invalidKeyIdentifier }

    let did = try getDidFromAbsoluteKid(absoluteKid: kid)
    let didDocument = try await didResolverRepository.fetchDidDoc(for: did)

    if didDocument.getDeactivated() {
      throw DidResolverHelperError.didDocumentDeactivated
    }

    guard
      let didJwk = try? didDocument.getKeyByMethodId(keyId: kid),
      let jwk = JWK(from: didJwk) else
    {
      throw DidResolverHelperError.jwkError
    }
    return jwk
  }

  func getURL(from did: String) throws -> URL {
    let did = try Did(did: did)
    guard let url = URL(string: did.getHttpsUrl()) else {
      throw DidResolverHelperError.invalidDidUrl
    }
    return url
  }

  // MARK: Private

  @Injected(\.didResolverRepository) private var didResolverRepository: DidResolverRepositoryProtocol
}

extension JWK {

  fileprivate init?(from jwk: Jwk) {
    guard let x = jwk.x, let y = jwk.y, let crv = jwk.crv, let kty = jwk.kty else {
      return nil
    }

    self.init(kty: kty, kid: jwk.kid, crv: crv, x: x, y: y)
  }
}
