import BITCore
import BITJWT
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - CheckAppRequestDetectorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol CheckAppRequestDetectorProtocol: Sendable {
  func callAsFunction(_ requestObject: Data) throws -> Bool
}

// MARK: - CheckAppRequestDetector

struct CheckAppRequestDetector: CheckAppRequestDetectorProtocol {

  // MARK: Internal

  func callAsFunction(_ requestObject: Data) throws -> Bool {
    guard let request = try? jwsDecoder.decode(AuthorizationRequestJWT.self, from: requestObject).payload else {
      throw CheckAppRequestDetectorError.invalidRequestObject
    }
    return request.clientIdentifier.isVerifierAttestation
  }

  // MARK: Private

  @Injected(\.jwsDecoder) private var jwsDecoder
}

// MARK: - CheckAppRequestDetectorError

enum CheckAppRequestDetectorError: String, AppError {
  case invalidRequestObject = "AC004"

  var failureReason: String? {
    switch self {
    case .invalidRequestObject: "Stored request object of the presentation activity could not be decoded"
    }
  }
}
