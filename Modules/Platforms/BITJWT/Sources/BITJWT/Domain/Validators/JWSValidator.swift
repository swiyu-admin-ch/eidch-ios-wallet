import BITCore
import FactoryKit
import Foundation

// MARK: - JWSValidatorError

enum JWSValidatorError: String, AppError {
  case notYetActivated = "SV400"
  case issuedAtInFuture = "SV401"
  case expired = "SV402"

  var failureReason: String? {
    switch self {
    case .notYetActivated: "JWS is not yet activated"
    case .issuedAtInFuture: "JWS has an 'issued at' in the future"
    case .expired: "JWS has expired"
    }
  }
}

// MARK: - JWSValidatorProtocol

public protocol JWSValidatorProtocol: Sendable {
  func validate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval) async throws
  func validateDate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval) throws
}

extension JWSValidatorProtocol {
  public func validate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval = Container.shared.dateBuffer()) async throws {
    try await validate(jws, activationBuffer: activationBuffer)
  }

  public func validateDate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval = Container.shared.dateBuffer()) throws {
    try validateDate(jws, activationBuffer: activationBuffer)
  }
}

// MARK: - JWSValidator

struct JWSValidator: JWSValidatorProtocol {

  // MARK: Internal

  func validate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval) async throws {
    try validateDate(jws, activationBuffer: activationBuffer)
    try await jwsSignatureValidator.validate(jws.rawJWS)
  }

  func validateDate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval) throws {
    let currentDate = Container.shared.currentDate()
    if let activatedAt = jws.payload.activatedAt, activatedAt > currentDate.addingTimeInterval(activationBuffer) {
      throw JWSValidatorError.notYetActivated
    }
    if let issuedAt = jws.payload.issuedAt, issuedAt >= currentDate.addingTimeInterval(activationBuffer) {
      throw JWSValidatorError.issuedAtInFuture
    }
    if jws.payload.isExpired {
      throw JWSValidatorError.expired
    }
  }

  // MARK: Private

  @Injected(\.jwsSignatureValidator) private var jwsSignatureValidator: JWSSignatureValidatorProtocol
}
