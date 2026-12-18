import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - ProtectedIssuanceValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol ProtectedIssuanceValidatorProtocol: Sendable {
  func callAsFunction(issuerDid: String, vcSchemaId: String, metadataWrapper: CredentialIssuerMetadataWrapper) async throws
}

// MARK: - ProtectedIssuanceValidator

struct ProtectedIssuanceValidator: ProtectedIssuanceValidatorProtocol {

  // MARK: Internal

  func callAsFunction(issuerDid: String, vcSchemaId: String, metadataWrapper: CredentialIssuerMetadataWrapper) async throws {
    let statement = try await trustStatementRepository.fetchProtectedIssuanceTrustListStatement(for: issuerDid)
    try await trustStatementValidator.validate(statement)
    guard statement.payload.vctValues.contains(vcSchemaId) else {
      return
    }

    try await validateAuthorizationTrustStatements(
      metadataWrapper.selectedCredential.protectedIssuanceAuthorizationTrustStatements,
      issuerDid: issuerDid,
      vct: vcSchemaId)
  }

  // MARK: Private

  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.trustStatementRepository) private var trustStatementRepository

  private func validateAuthorizationTrustStatements(
    _ statements: [ProtectedIssuanceAuthorizationTrustStatement],
    issuerDid: String,
    vct: String) async throws
  {
    for authorization in statements where authorization.payload.canIssue.vct == vct {
      do {
        try await trustStatementValidator.validate(authorization, for: issuerDid)
        return
      } catch {
        continue
      }
    }
    throw GovernanceError.unauthorizedIssuance
  }
}
