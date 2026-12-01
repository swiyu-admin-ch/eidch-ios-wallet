import BITCore
import BITJWT
import BITSdJWT
import FactoryKit
import Foundation

// MARK: - TokenStatusListDecoder

struct TokenStatusListDecoder: TokenStatusListDecoderProtocol {

  // MARK: Internal

  enum DecoderError: String, AppError {
    case invalidStatusJWT = "SL300"

    var failureReason: String? {
      switch self {
      case .invalidStatusJWT: "Token status list is not valid base64 encoded data"
      }
    }
  }

  func decode(_ jws: JWS<TokenStatusList>, index: Int) throws -> StatusCode {
    let statusList = jws.payload.statusList
    guard let listData = Data(base64URLEncoded: statusList.list) else {
      throw DecoderError.invalidStatusJWT
    }
    return try tokenStatusListByteDecoder.decode(listData.decompressedWithLimit(), bits: statusList.bits, index: index)
  }

  // MARK: Private

  @Injected(\.tokenStatusListByteDecoder) private var tokenStatusListByteDecoder: TokenStatusListByteDecoderProtocol

}
