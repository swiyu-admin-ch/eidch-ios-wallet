import BITCore
import BITJWT
import FactoryKit
import Foundation

// MARK: - TokenStatusListByteDecoder

struct TokenStatusListByteDecoder: TokenStatusListByteDecoderProtocol {

  // MARK: Internal

  enum DecoderError: String, AppError {
    case indexOutOfBounds = "TL000"
    case unsupportedBitSize = "TL001"

    var failureReason: String? {
      switch self {
      case .indexOutOfBounds: "Token status list index is out of bounds"
      case .unsupportedBitSize: "Token status list bit size is not 1, 2, 4 or 8"
      }
    }
  }

  func decode(_ statusList: Data, bits: Int, index: Int) throws -> StatusCode {
    try validate(bits: bits, index: index, listLength: statusList.count)

    let bitOffset = index * bits
    let entryIndex = bitOffset / 8
    let entryByte = statusList[entryIndex]
    // The starting position of the status in the Byte
    let bitIndex = bitOffset % 8

    // Drop all bits larger than our status
    let mask = UInt8(clamping: ((1 << bitIndex) << bits) - 1)
    let maskedByte = entryByte & mask

    // Shift the status to the start of the byte so 1 = revoked, 2 = suspended, etc, also removed all bits smaller than our status
    return StatusCode(maskedByte >> bitIndex)
  }

  // MARK: Private

  private func validate(bits: Int, index: Int, listLength: Int) throws {
    guard [1, 2, 4, 8].contains(bits) else {
      throw DecoderError.unsupportedBitSize
    }

    guard index >= 0, index < listLength * 8 / bits else {
      throw DecoderError.indexOutOfBounds
    }
  }
}
