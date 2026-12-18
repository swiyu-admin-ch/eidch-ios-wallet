import BITClaimsPathPointer
import BITCredentialShared
import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ActivityCredentialRendererProtocol: Sendable {
  func callAsFunction(batchItemId: UUID, claimPaths: [ClaimsPathPointer], status: CredentialStatus) async throws -> ActivityDetailCredential
}
