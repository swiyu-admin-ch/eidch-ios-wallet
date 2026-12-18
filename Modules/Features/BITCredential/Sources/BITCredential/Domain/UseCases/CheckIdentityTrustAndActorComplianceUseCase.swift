import BITAnalytics
import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITJWT
import BITNonCompliance
import BITOpenID
import FactoryKit
import Foundation
import Spyable

// MARK: - CheckIdentityTrustAndActorComplianceUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol CheckIdentityTrustAndActorComplianceUseCaseProtocol: Sendable {
  func callAsFunction(for credential: VerifiableCredential) async throws -> ActorComplianceResult
}

// MARK: - CheckIdentityTrustAndActorComplianceUseCase

struct CheckIdentityTrustAndActorComplianceUseCase: CheckIdentityTrustAndActorComplianceUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(for credential: VerifiableCredential) async throws -> ActorComplianceResult {
    guard let bundleItem = credential.displayBundleItem else {
      throw CheckIdentityTrustAndActorComplianceUseCaseError.missingBundleItem
    }
    let anyCredential = try await createAnyCredentialUseCase.execute(from: bundleItem.payload, format: credential.format)
    let idTS = identityTrustStatement(of: credential)
    guard let idTS else { throw GovernanceError.unverifiedActor }
    do {
      try await trustStatementValidator.validate(idTS, for: anyCredential.issuer)
    } catch TrustStatementValidatorError.validationFailed {
      throw GovernanceError.unverifiedActor
    }

    do {
      return try await nonComplianceRepository.fetchActorCompliance(for: anyCredential.issuer)
    } catch {
      analytics.log(errorEvent: AnalyticsErrorEvent.couldNotFetchActorCompliance(error: error))
    }
    return .unavailable
  }

  // MARK: Private

  @Injected(\.nonComplianceRepository) private var nonComplianceRepository
  @Injected(\.createAnyCredentialUseCase) private var createAnyCredentialUseCase
  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.analytics) private var analytics

  private func identityTrustStatement(of credential: VerifiableCredential) -> IdentityTrustStatement? {
    guard let issuerMetadata = credential.media.first(where: { $0.kind == .issuerMetadata }) else {
      return nil
    }
    return StoredIssuerMetadata.decode(issuerMetadata)?.identityTrustStatement
  }
}

// MARK: - CheckIdentityTrustAndActorComplianceUseCaseError

enum CheckIdentityTrustAndActorComplianceUseCaseError: String, AppError {
  case missingBundleItem = "IC000"

  var failureReason: String? {
    switch self {
    case .missingBundleItem: "Credential has no bundle item to read the issuer from"
    }
  }
}

// MARK: - CheckIdentityTrustAndActorComplianceUseCase.AnalyticsErrorEvent

extension CheckIdentityTrustAndActorComplianceUseCase {
  enum AnalyticsErrorEvent: AnalyticsErrorEventProtocol {
    func error() -> any Error {
      switch self {
      case .couldNotFetchActorCompliance(let error):
        error
      }
    }

    case couldNotFetchActorCompliance(error: Error)
  }
}
