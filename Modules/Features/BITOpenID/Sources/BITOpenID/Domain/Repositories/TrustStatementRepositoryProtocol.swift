import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol TrustStatementRepositoryProtocol: Sendable {
  func fetchProtectedIssuanceTrustListStatement(for subjectDid: String) async throws -> ProtectedIssuanceTrustListStatement
}
