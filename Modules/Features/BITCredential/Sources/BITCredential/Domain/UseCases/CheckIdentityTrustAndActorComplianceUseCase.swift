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
  func callAsFunction(for credential: VerifiableCredential) async throws -> ActorCompliance
}

// MARK: - CheckIdentityTrustAndActorComplianceUseCase

struct CheckIdentityTrustAndActorComplianceUseCase: CheckIdentityTrustAndActorComplianceUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(for credential: VerifiableCredential) async throws -> ActorCompliance {
    let bundleItem = try selectCredentialBundleItemUseCase(credential)
    let anyCredential = try await createAnyCredentialUseCase.execute(from: bundleItem.payload, format: credential.format)
    let idTS = credentialIssuerMetadata(of: credential)?.identityTrustStatement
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
    return .notCompliant(nil)
  }

  // MARK: Private

  @Injected(\.nonComplianceRepository) private var nonComplianceRepository
  @Injected(\.createAnyCredentialUseCase) private var createAnyCredentialUseCase
  @Injected(\.selectCredentialBundleItemUseCase) private var selectCredentialBundleItemUseCase
  @Injected(\.trustStatementValidator) private var trustStatementValidator
  @Injected(\.jwsDecoder) private var jwsDecoder
  @Injected(\.analytics) private var analytics

  private func credentialIssuerMetadata(of credential: VerifiableCredential) -> CredentialIssuerMetadata? {
    guard let rawMetadata = credential.rawCredentialData?.rawOIDMetadata else { return nil }
    let metadataJWT: CredentialIssuerMetadataJWT? = if let metadataJWS = try? jwsDecoder.decode(CredentialIssuerMetadataJWT.self, from: rawMetadata) {
      metadataJWS.payload
    } else {
      try? JSONDecoder(dateDecodingStrategy: .secondsSince1970).decode(CredentialIssuerMetadataJWT.self, from: rawMetadata)
    }
    return metadataJWT?.credentialIssuerMetadata
  }
}

// MARK: CheckIdentityTrustAndActorComplianceUseCase.AnalyticsErrorEvent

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
