import BITAnyCredentialFormat
import BITEntities

extension BatchEntity.Format {
  public init(_ format: CredentialFormat) {
    switch format {
    case .vcSdJwt: self = .vcSdJwt
    case .dcSdJwt: self = .dcSdJwt
    }
  }
}
