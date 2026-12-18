import Foundation
import Testing
@testable import BITOpenID

// MARK: - TokenStatusListByteDecoderTests

@Suite
struct TokenStatusListByteDecoderTests {

  // MARK: Internal

  @Test(arguments: [
    (index: 0, expected: 1),
    (index: 1, expected: 2),
    (index: 6, expected: 0),
    (index: 10, expected: 3),
  ])
  func decode_statusListWith3BytesAnd2Bits_returnsExpectedStatusCode(index: Int, expected: Int) throws {
    let value = try decoder.decode(Data(fromArray: Self.BYTES), bits: 2, index: index)

    #expect(value == expected)
  }

  @Test(arguments: [
    (index: 0, expected: 1),
    (index: 1, expected: 0),
    (index: 2, expected: 0),
    (index: 3, expected: 1),
    (index: 4, expected: 0),
    (index: 5, expected: 0),
    (index: 6, expected: 1),
    (index: 7, expected: 1),
  ])
  func decode_statusListWith1ByteAnd1Bit_returnsExpectedStatusCode(index: Int, expected: Int) throws {
    let value = try decoder.decode(Data(fromArray: Self.BYTES_SHORT), bits: 1, index: index)

    #expect(value == expected)
  }

  @Test(arguments: [
    (index: 0, expected: 9),
    (index: 1, expected: 12),
  ])
  func decode_statusListWith1ByteAnd4Bits_returnsExpectedStatusCode(index: Int, expected: Int) throws {
    let value = try decoder.decode(Data(fromArray: Self.BYTES_SHORT), bits: 4, index: index)

    #expect(value == expected)
  }

  @Test
  func decode_statusListWith1ByteAnd8Bits_returnsExpectedStatusCode() throws {
    let value = try decoder.decode(Data(fromArray: Self.BYTES_SHORT), bits: 8, index: 0)

    #expect(value == 201)
  }

  @Test(arguments: [
    (bits: 2, index: 1000),
    (bits: 8, index: 1),
    (bits: 8, index: -1),
    (bits: 8, index: Int.max),
  ])
  func decode_indexOutOfBounds_throws(bits: Int, index: Int) {
    #expect(throws: TokenStatusListByteDecoder.DecoderError.indexOutOfBounds) {
      try decoder.decode(Data(fromArray: Self.BYTES_SHORT), bits: bits, index: index)
    }
  }

  @Test(arguments: [
    (bits: 5, index: 1),
    (bits: 0, index: 0),
  ])
  func decode_unsupportedBitSize_throws(bits: Int, index: Int) {
    #expect(throws: TokenStatusListByteDecoder.DecoderError.unsupportedBitSize) {
      try decoder.decode(Data(fromArray: Self.BYTES_SHORT), bits: bits, index: index)
    }
  }

  // MARK: Private

  // Create a token status list like in 9.1 of https://www.ietf.org/archive/id/draft-ietf-oauth-status-list-02.html#name-further-examples
  private static let BYTES = [0xC9, 0x44, 0xF9] as [UInt8] // "110010010100010011111001"
  private static let BYTES_SHORT = [0xC9] as [UInt8] // "11001001"

  private let decoder = TokenStatusListByteDecoder()
}

extension Data {
  fileprivate init(fromArray values: [some Any]) {
    self = values.withUnsafeBytes { Data($0) }
  }
}
