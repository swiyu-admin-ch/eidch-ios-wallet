import Alamofire
import BITNetworking
import Foundation
import Moya

// MARK: - PresentationEndpoint

enum PresentationEndpoint {
  case authorizationRequest(url: URL)
  case submission(url: URL, jwe: String)
  case errorSubmission(url: URL, presentationErrorBody: AuthorizationResponseErrorBody)
}

// MARK: TargetType

extension PresentationEndpoint: TargetType {
  var baseURL: URL {
    switch self {
    case .authorizationRequest(let url),
         .errorSubmission(url: let url, _),
         .submission(let url, _):
      url
    }
  }

  var path: String {
    switch self {
    case .authorizationRequest,
         .errorSubmission,
         .submission:
      ""
    }
  }

  var method: Moya.Method {
    switch self {
    case .authorizationRequest:
      .get
    case .errorSubmission,
         .submission: .post
    }
  }

  var task: Moya.Task {
    switch self {
    case .authorizationRequest:
      .requestPlain
    case .submission(_, jwe: let jwe):
      .requestParameters(parameters: ["response": jwe], encoding: URLEncoding.httpBody)
    case .errorSubmission(_, presentationErrorBody: let presentationErrorBody):
      .requestParameters(parameters: presentationErrorBody.asDictionary(), encoding: URLEncoding.httpBody)
    }
  }

  var headers: [String: String]? {
    switch self {
    case .authorizationRequest: [
        NetworkHeader.accept("application/oauth-authz-req+jwt, application/jwt"),
      ].raw
    case .errorSubmission:
      [
        NetworkHeader.form,
      ].raw
    case .submission:
      [
        NetworkHeader.form,
        NetworkHeader.swiyuAPIVersion("2"),
      ].raw
    }
  }
}
