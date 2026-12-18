import BITJWT
import BITSdJWT
import Foundation

// MARK: - TrustStatementJWT

public protocol TrustStatementJWT: JWT {
  var status: VcSdJwtTokenStatus? { get }
}

// MARK: - TrustStatementElement

struct TrustStatementElement<Value: Decodable>: Decodable {
  let value: Value?

  init(from decoder: Decoder) {
    value = try? Value(from: decoder)
  }
}
