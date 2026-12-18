import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITJWT
@testable import BITNonCompliance
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct PrepareCredentialIssuanceUseCaseTests {

  // MARK: Lifecycle

  init() {
    let fetchMetadataUseCase = FetchMetadataUseCaseProtocolSpy()
    fetchMetadataUseCase.callAsFunctionForReturnValue = Self.metadataJws
    let didResolverHelper = DidResolverHelperProtocolSpy()
    didResolverHelper.getDidFromReturnValue = Self.issuerDid
    let protectedIssuanceValidator = ProtectedIssuanceValidatorProtocolSpy()
    let checkIdentityTrustAndActorComplianceUseCase = CheckIdentityTrustAndActorComplianceUseCaseProtocolSpy()
    checkIdentityTrustAndActorComplianceUseCase.callAsFunctionForReturnValue = Self.actorComplianceResult

    self.fetchMetadataUseCase = fetchMetadataUseCase
    self.didResolverHelper = didResolverHelper
    self.protectedIssuanceValidator = protectedIssuanceValidator
    self.checkIdentityTrustAndActorComplianceUseCase = checkIdentityTrustAndActorComplianceUseCase

    Container.shared.fetchMetadataUseCase.register { fetchMetadataUseCase }
    Container.shared.didResolverHelper.register { didResolverHelper }
    Container.shared.protectedIssuanceValidator.register { protectedIssuanceValidator }
    Container.shared.checkIdentityTrustAndActorComplianceUseCase.register { checkIdentityTrustAndActorComplianceUseCase }
    useCase = PrepareCredentialIssuanceUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsContext() async throws {
    let context = try await useCase(offer: Self.offer)

    let vcSchemaId = context.metadataWrapper.selectedCredential.vcSchemaId
    #expect(context.offer == Self.offer)
    #expect(context.metadataWrapper.credentialConfigurationId == Self.offer.credentialConfigurationIds.first)
    #expect(fetchMetadataUseCase.callAsFunctionForReceivedIssuerURL == Self.offer.issuer)
    #expect(didResolverHelper.getDidFromReceivedKid == Self.metadataJws.header.keyIdentifier)
    #expect(protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperCallsCount == 1)
    #expect(protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperReceivedArguments?.issuerDid == Self.issuerDid)
    #expect(protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperReceivedArguments?.vcSchemaId == vcSchemaId)
  }

  @Test
  func callAsFunction_unverifiedActor_throwsBeforeTrustChecks() async {
    fetchMetadataUseCase.callAsFunctionForThrowableError = GovernanceError.unverifiedActor

    await #expect(throws: GovernanceError.unverifiedActor) {
      _ = try await useCase(offer: Self.offer)
    }
    #expect(!protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperCalled)
  }

  @Test
  func callAsFunction_unresolvableSigner_throwsBeforeTrustChecks() async {
    didResolverHelper.getDidFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(offer: Self.offer)
    }
    #expect(!protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperCalled)
  }

  @Test
  func callAsFunction_unauthorizedProtectedIssuance_throws() async {
    protectedIssuanceValidator.callAsFunctionIssuerDidVcSchemaIdMetadataWrapperThrowableError = GovernanceError.unauthorizedIssuance

    await #expect(throws: GovernanceError.unauthorizedIssuance) {
      _ = try await useCase(offer: Self.offer)
    }
  }

  // MARK: Private

  private static let offer = CredentialOffer.Mock.sample
  private static let metadataJws = CredentialIssuerMetadataJWT.Mock.sampleNoBatch
  private static let issuerDid = "did:example:issuer"
  private static let actorComplianceResult = ActorComplianceResult(compliance: .compliant)

  private let useCase: PrepareCredentialIssuanceUseCase
  private let fetchMetadataUseCase: FetchMetadataUseCaseProtocolSpy
  private let didResolverHelper: DidResolverHelperProtocolSpy
  private let protectedIssuanceValidator: ProtectedIssuanceValidatorProtocolSpy
  private let checkIdentityTrustAndActorComplianceUseCase: CheckIdentityTrustAndActorComplianceUseCaseProtocolSpy
}
