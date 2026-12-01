import BITCore
import Foundation
import JWSETKit

// MARK: - DetachedJWS

/// A JWS whose payload is transported outside of the JWS itself, as specified by https://www.rfc-editor.org/rfc/rfc7797
public struct DetachedJWS: Equatable, Sendable {

  // MARK: Lifecycle

  public init(rawJWS: String) throws {
    let header = try withAppError(wrappingAs: DetachedJWSError.initFailed) {
      let jws = try JSONWebSignaturePlain(from: rawJWS)
      return try JWSHeader(from: jws)
    }
    self.header = header
    self.rawJWS = rawJWS
  }

  // MARK: Public

  /// The header of the detached JWS
  public let header: JWSHeader

  /// Raw detached JWS as it was received
  public let rawJWS: String

}

// MARK: - DetachedJWSError

enum DetachedJWSError: AppError {
  case initFailed(Error)

  var code: String {
    switch self {
    case .initFailed: "DJ000"
    }
  }

  var failureReason: String? {
    switch self {
    case .initFailed(let error): "Detached JWS could not be initialized, reason: \(error.localizedDescription)"
    }
  }

  static func == (lhs: DetachedJWSError, rhs: DetachedJWSError) -> Bool {
    switch (lhs, rhs) {
    case (.initFailed, .initFailed): true
    }
  }
}
