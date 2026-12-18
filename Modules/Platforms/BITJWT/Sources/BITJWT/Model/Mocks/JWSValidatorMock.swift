#if DEBUG
import Foundation

public final class JWSValidatorMock<U: JWT>: JWSValidatorProtocol, @unchecked Sendable {

  public var validateActivationBufferReceivedJws: JWS<U>?
  public var validateActivationBufferReceivedActivationBuffer: TimeInterval?
  public var validateActivationBufferCallsCount = 0

  public var validateThrowableError: Error?

  public var validateDateActivationBufferReceivedJws: JWS<U>?
  public var validateDateActivationBufferReceivedActivationBuffer: TimeInterval?
  public var validateDateActivationBufferCallsCount = 0

  public var validateDateThrowableError: Error?

  public func validate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval) async throws {
    validateActivationBufferCallsCount += 1
    validateActivationBufferReceivedJws = jws as? JWS<U>
    validateActivationBufferReceivedActivationBuffer = activationBuffer
    if let throwingError = validateThrowableError {
      throw throwingError
    }
  }

  public func validateDate(_ jws: JWS<some JWT>, activationBuffer: TimeInterval) throws {
    validateDateActivationBufferCallsCount += 1
    validateDateActivationBufferReceivedJws = jws as? JWS<U>
    validateDateActivationBufferReceivedActivationBuffer = activationBuffer
    if let throwingError = validateDateThrowableError {
      throw throwingError
    }
  }

}
#endif
