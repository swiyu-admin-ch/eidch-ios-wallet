#if DEBUG
import Foundation
@testable import BITCore

extension AuthorizationResponseErrorBody: Mockable {
  enum Mock {
    static let sampleData: Data = Mocker.getData(fromFile: "authorization-response-error-body", bundle: Bundle.module) ?? Data()
    static func sample() -> AuthorizationResponseErrorBody {
      Mocker.decode(fromData: sampleData)
    }
  }
}
#endif
