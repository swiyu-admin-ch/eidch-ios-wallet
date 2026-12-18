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

    self.nonComplianceRepository = nonComplianceRepository
    self.createAnyCredentialUseCase = createAnyCredentialUseCase
    self.trustStatementValidator = trustStatementValidator

    Container.shared.nonComplianceRepository.register { nonComplianceRepository }
    Container.shared.createAnyCredentialUseCase.register { createAnyCredentialUseCase }
    Container.shared.trustStatementValidator.register { trustStatementValidator }
    useCase = CheckIdentityTrustAndActorComplianceUseCase()

    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential
    nonComplianceRepository.fetchActorComplianceForReturnValue = mockActorComplianceResult
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsTrustInformationAndActorCompliance() async throws {
    let check = try await useCase(for: mockCredential)

    #expect(check == mockActorComplianceResult)
  }

  @Test
  func callAsFunction_success_assertParametersAndCount() async throws {
    _ = try await useCase(for: mockCredential)
    let selectedBundleItem = try #require(mockCredential.displayBundleItem)

    #expect(createAnyCredentialUseCase.executeFromFormatCallsCount == 1)
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.payload == selectedBundleItem.payload)
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.format == mockCredential.format)

    #expect(nonComplianceRepository.fetchActorComplianceForCallsCount == 1)
    #expect(nonComplianceRepository.fetchActorComplianceForReceivedSubjectDid == mockAnyCredential.issuer)

    #expect(trustStatementValidator.validateForCallsCount == 1)
    #expect(trustStatementValidator.validateForReceivedSubjectDid == mockAnyCredential.issuer)
  }

  @Test
  func callAsFunction_signedIssuerMetadata_validatesItsIdentityTrustStatement() async throws {
    var credential = VerifiableCredential.Mock.diploma
    credential.media = try [
      CredentialMedia(kind: .issuerMetadata, mimeType: MimeType.jwt.rawValue, data: CredentialIssuerMetadata.Mock.jws(from: CredentialIssuerMetadata.Mock.sampleData)),
    ]

    _ = try await useCase(for: credential)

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

    let check = try await useCase(for: mockCredential)

    #expect(check.compliance == .notCompliant(nil))
    #expect(check.statement == nil)
  }

  @Test
  func callAsFunction_createAnyCredentialFails_throwsError() async {
    createAnyCredentialUseCase.executeFromFormatThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(for: mockCredential)
    }
  }

  @Test
  func callAsFunction_noStoredIssuerMetadata_throwsUnverifiedActor() async {
    var credential = mockCredential
    credential.media = []

    await #expect(throws: GovernanceError.unverifiedActor) {
      _ = try await useCase(for: credential)
    }
  }

  @Test
  func callAsFunction_noBundleItem_throwsMissingBundleItem() async {
    var credential = mockCredential
    credential.bundleItems = []

    await #expect(throws: CheckIdentityTrustAndActorComplianceUseCaseError.missingBundleItem) {
      _ = try await useCase(for: credential)
    }
  }

  // MARK: Private

  private static let issuerDid = "did:example:issuer"

  private let mockCredential = {
    var credential = VerifiableCredential.Mock.sample
    credential.media = VerifiableCredential.Mock.sampleMedia
    return credential
  }()

  private let mockAnyCredential = MockAnyCredential()
  private let mockActorComplianceResult = ActorComplianceResult(
    compliance: .notCompliant(LocalizedDisplay(values: ["en": "reason EN"])),
    statement: Data("statement".utf8))

  private let useCase: CheckIdentityTrustAndActorComplianceUseCase
  private let nonComplianceRepository: NonComplianceRepositoryProtocolSpy
  private let createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy
  private let trustStatementValidator: TrustStatementValidatorProtocolSpy<IdentityTrustStatementJWT>
}
