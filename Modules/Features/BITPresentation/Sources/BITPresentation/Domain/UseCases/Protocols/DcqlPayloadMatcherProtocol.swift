import BITAnyCredentialFormat
import BITOpenID
import BITSwiyuShared
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol DcqlPayloadMatcherProtocol: Sendable {

  func matches(of dcqlQuery: KMP.DcqlQuery, in payloads: [String: CredentialFormat]) async throws -> [DcqlPayloadMatch]

}
