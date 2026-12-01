import BITCredentialShared
import BITOpenID
import BITSwiyuShared
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol DcqlCredentialMatcherProtocol: Sendable {

  func match(credentials: [VerifiableCredential], with dcqlQuery: KMP.DcqlQuery) async throws -> [CompatibleCredential]

}
