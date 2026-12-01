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

    guard let authorizationTrustStatement = metadataWrapper.selectedCredential.protectedIssuanceAuthorizationTrustStatement else {
      throw GovernanceError.unauthorizedIssuance
    }

    try await validateAuthorizationTrustStatement(authorizationTrustStatement, issuerDid: issuerDid, vct: vcSchemaId)
  }

  // MARK: Private

  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.trustStatementRepository) private var trustStatementRepository

  private func validateAuthorizationTrustStatement(_ statement: ProtectedIssuanceAuthorizationTrustStatement, issuerDid: String, vct: String) async throws {
    guard statement.payload.canIssue.vct == vct else {
      throw GovernanceError.unauthorizedIssuance
    }

    do {
      try await trustStatementValidator.validate(statement, for: issuerDid)
    } catch TrustStatementValidatorError.validationFailed {
      throw GovernanceError.unauthorizedIssuance
    }
  }
}
