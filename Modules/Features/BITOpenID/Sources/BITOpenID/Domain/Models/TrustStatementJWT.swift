import BITJWT
import BITSdJWT
import Foundation

// MARK: - TrustStatementJWT

public protocol TrustStatementJWT: JWT {
  var status: VcSdJwtTokenStatus? { get }
}
