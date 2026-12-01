import BITJWT
import Foundation
import Spyable

// MARK: - TokenStatusListDecoderProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol TokenStatusListDecoderProtocol: Sendable {
  func decode(_ jws: JWS<TokenStatusList>, index: Int) throws -> StatusCode
}
