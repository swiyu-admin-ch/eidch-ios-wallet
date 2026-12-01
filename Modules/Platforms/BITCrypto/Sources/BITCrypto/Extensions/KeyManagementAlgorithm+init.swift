import BITCore
import Foundation
import JWSETKit

extension JSONWebKeyEncryptionAlgorithm {

  // MARK: Lifecycle

  init(from jwk: JWK) throws {
    guard let alg = jwk.alg else {
      throw KeyManagementAlgorithmError.notFound
    }

    let algorithm = JSONWebKeyEncryptionAlgorithm(rawValue: alg)
    guard algorithm.keyType != nil else {
      throw KeyManagementAlgorithmError.creationError
    }
    self = algorithm
  }

  // MARK: Internal

  enum KeyManagementAlgorithmError: String, AppError {
    case notFound = "KM000"
    case creationError = "KM001"

    var failureReason: String? {
      switch self {
      case .notFound: "No algorithm found on JWK during JWE encryption"
      case .creationError: "Key type of algorithm is invalid used for JWE encryption"
      }
    }
  }
}
