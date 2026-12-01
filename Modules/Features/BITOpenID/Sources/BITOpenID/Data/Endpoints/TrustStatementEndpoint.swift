import BITNetworking
import Foundation
import Moya

// MARK: - TrustStatementEndpoint

enum TrustStatementEndpoint {
  case protectedIssuanceTrustList(url: URL)
}

// MARK: TargetType

extension TrustStatementEndpoint: TargetType {

  var baseURL: URL {
    switch self {
    case .protectedIssuanceTrustList(let baseUrl):
      baseUrl
    }
  }

  var path: String {
    switch self {
    case .protectedIssuanceTrustList:
      "api/v2/protected-issuance-trust-list"
    }
  }

  var method: Moya.Method {
    switch self {
    case .protectedIssuanceTrustList:
      .get
    }
  }

  var task: Task {
    switch self {
    case .protectedIssuanceTrustList:
      .requestPlain
    }
  }

  var headers: [String: String]? {
    switch self {
    case .protectedIssuanceTrustList:
      NetworkHeader.standard.raw
    }
  }
}
