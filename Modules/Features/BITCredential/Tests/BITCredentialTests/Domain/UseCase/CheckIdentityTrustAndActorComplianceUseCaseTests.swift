import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITJWT
@testable import BITNonCompliance
@testable import BITOpenID
@testable import BITTestingCore

// swiftlint:disable force_unwrapping

@Suite(.container)
struct CheckIdentityTrustAndActorComplianceUseCaseTests {

  // MARK: Lifecycle

  init() {
    let nonComplianceRepository = NonComplianceRepositoryProtocolSpy()
    let createAnyCredentialUseCase = CreateAnyCredentialUseCaseProtocolSpy()
    let trustStatementValidator = TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>()
    let selectCredentialBundleItemUseCase = SelectCredentialBundleItemUseCaseProtocolSpy()
    selectCredentialBundleItemUseCase.callAsFunctionClosure = {
      $0.bundleItems.first!
    }

    self.nonComplianceRepository = nonComplianceRepository
    self.createAnyCredentialUseCase = createAnyCredentialUseCase
    self.trustStatementValidator = trustStatementValidator
    self.selectCredentialBundleItemUseCase = selectCredentialBundleItemUseCase

    Container.shared.nonComplianceRepository.register { nonComplianceRepository }
    Container.shared.createAnyCredentialUseCase.register { createAnyCredentialUseCase }
    Container.shared.trustStatementValidator.register { trustStatementValidator }
    Container.shared.selectCredentialBundleItemUseCase.register { selectCredentialBundleItemUseCase }
    useCase = CheckIdentityTrustAndActorComplianceUseCase()

    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential
    nonComplianceRepository.fetchActorComplianceForReturnValue = mockActorCompliance
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsTrustInformationAndActorCompliance() async throws {
    let actorCompliance = try await useCase(for: mockCredential)

    #expect(actorCompliance == mockActorCompliance)
  }

  @Test
  func callAsFunction_success_assertParametersAndCount() async throws {
    _ = try await useCase(for: mockCredential)
    let selectedBundleItem = try selectCredentialBundleItemUseCase(mockCredential)

    #expect(createAnyCredentialUseCase.executeFromFormatCallsCount == 1)
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.payload == selectedBundleItem.payload)
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.format == mockCredential.format)

    #expect(nonComplianceRepository.fetchActorComplianceForCallsCount == 1)
    #expect(nonComplianceRepository.fetchActorComplianceForReceivedSubjectDid == mockAnyCredential.issuer)

    #expect(trustStatementValidator.validateForCallsCount == 1)
    #expect(trustStatementValidator.validateForReceivedSubjectDid == mockAnyCredential.issuer)
  }

  @Test
  func callAsFunction_invalidIdentityTrustStatement_throwsGovernenceError() async {
    trustStatementValidator.validateForThrowingError = TrustStatementValidatorError.validationFailed

    await #expect(throws: GovernanceError.unverifiedActor) {
      _ = try await useCase(for: mockCredential)
    }
  }

  @Test
  func callAsFunction_validatorThrows_rethrows() async {
    trustStatementValidator.validateForThrowingError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(for: mockCredential)
    }
  }

  @Test
  func callAsFunction_fetchActorComplianceFails_returnsNotCompliantWithoutReason() async throws {
    nonComplianceRepository.fetchActorComplianceForThrowableError = TestingError.error

    let actorCompliance = try await useCase(for: mockCredential)

    #expect(actorCompliance == .notCompliant(nil))
  }

  @Test
  func callAsFunction_createAnyCredentialFails_throwsError() async {
    createAnyCredentialUseCase.executeFromFormatThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(for: mockCredential)
    }
  }

  @Test
  func callAsFunctionIssuerDid_withoutMetadata_throws() async {
    var credential = mockCredential
    credential.rawCredentialData = nil

    await #expect(throws: GovernanceError.unverifiedActor) {
      _ = try await useCase(for: credential)
    }
  }

  // MARK: Private

  private static let issuerDid = "did:example:issuer"

  private let mockCredential = VerifiableCredential.Mock.sample
  private let mockAnyCredential = MockAnyCredential()
  private let mockActorCompliance = ActorCompliance.notCompliant(LocalizedDisplay(values: ["en": "reason EN"]))

  private let useCase: CheckIdentityTrustAndActorComplianceUseCase
  private let nonComplianceRepository: NonComplianceRepositoryProtocolSpy
  private let createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy
  private let trustStatementValidator: TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>
  private let selectCredentialBundleItemUseCase: SelectCredentialBundleItemUseCaseProtocolSpy
}
