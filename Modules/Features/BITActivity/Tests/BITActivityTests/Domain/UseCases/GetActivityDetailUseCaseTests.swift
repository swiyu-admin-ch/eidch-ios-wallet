import BITClaimsPathPointer
import BITCredentialShared
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITTestingCore

@Suite(.container)
struct GetActivityDetailUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = ActivityRepositoryProtocolSpy()
    repository.getDetailReturnValue = .issuance(Self.issuance)
    let actorDisplayRenderer = ActivityActorDisplayRendererProtocolSpy()
    actorDisplayRenderer.issuerDisplaysBatchIdReturnValue = [Self.actorDisplay]
    actorDisplayRenderer.verifierDisplaysRequestObjectReturnValue = [Self.actorDisplay]
    let credentialRenderer = ActivityCredentialRendererProtocolSpy()
    credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusReturnValue = Self.credential
    let claimsResolver = PresentedClaimsResolverProtocolSpy()
    claimsResolver.callAsFunctionRequestObjectBatchItemIdReturnValue = Self.claimPaths
    let complianceReader = ActorComplianceReaderProtocolSpy()
    complianceReader.callAsFunctionStatementActorDidReturnValue = Self.notCompliant
    let checkAppDetector = CheckAppRequestDetectorProtocolSpy()
    checkAppDetector.callAsFunctionReturnValue = false

    Container.shared.activityRepository.register { repository }
    Container.shared.activityActorDisplayRenderer.register { actorDisplayRenderer }
    Container.shared.activityCredentialRenderer.register { credentialRenderer }
    Container.shared.presentedClaimsResolver.register { claimsResolver }
    Container.shared.actorComplianceReader.register { complianceReader }
    Container.shared.checkAppRequestDetector.register { checkAppDetector }

    self.repository = repository
    self.actorDisplayRenderer = actorDisplayRenderer
    self.credentialRenderer = credentialRenderer
    self.claimsResolver = claimsResolver
    self.complianceReader = complianceReader
    self.checkAppDetector = checkAppDetector
    useCase = GetActivityDetailUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_issuance_buildsTheDetailFromTheBatch() async throws {
    let detail = try await useCase(Self.issuance.id)

    #expect(detail == ActivityDetail(
      id: Self.issuance.id,
      type: .issuance,
      createdAt: Self.issuance.createdAt,
      actorDisplay: Self.actorDisplay,
      actorTrust: .trusted,
      actorCompliance: .notCompliant,
      nonComplianceReasonDisplay: Self.reason,
      credential: Self.credential,
      reportEvidence: .issuance(IssuanceActivityEvidence(
        issuerDid: Self.issuance.issuerDid,
        issuerUrl: Self.issuance.issuerUrl,
        createdAt: Self.issuance.createdAt,
        signedMetadataJwt: Self.issuance.signedMetadataJwt,
        ocaBundle: Self.issuance.ocaBundle,
        issuedCredential: "payload"))))
    #expect(repository.getDetailReceivedId == Self.issuance.id)
    #expect(actorDisplayRenderer.issuerDisplaysBatchIdReceivedBatchId == Self.issuance.batchId)
    #expect(complianceReader.callAsFunctionStatementActorDidReceivedArguments?.statement == Self.issuance.complianceStatement)
    #expect(complianceReader.callAsFunctionStatementActorDidReceivedArguments?.actorDid == Self.issuance.issuerDid)
    #expect(credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusReceivedArguments?.batchItemId == Self.issuance.displayedItemId)
    #expect(credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusReceivedArguments?.claimPaths == [])
    #expect(credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusReceivedArguments?.status == .revoked)
    #expect(claimsResolver.callAsFunctionRequestObjectBatchItemIdCallsCount == 0)
  }

  @Test
  func callAsFunction_issuanceWithoutItem_throws() async {
    repository.getDetailReturnValue = .issuance(IssuanceActivityRecord.Mock.create(displayedItemId: nil))

    await #expect(throws: GetActivityDetailError.credentialItemNotFound) {
      try await useCase(Self.issuance.id)
    }
  }

  @Test(arguments: [ActivityType.presentationAccepted, .presentationDeclined])
  func callAsFunction_presentation_buildsTheDetailFromThePresentedItem(type: ActivityType) async throws {
    let presentation = PresentationActivityRecord.Mock.create(type: type, status: .suspended)
    repository.getDetailReturnValue = .presentation(presentation)

    let detail = try await useCase(presentation.id)

    #expect(detail == ActivityDetail(
      id: presentation.id,
      type: type,
      createdAt: presentation.createdAt,
      actorDisplay: Self.actorDisplay,
      actorTrust: .trusted,
      actorCompliance: .notCompliant,
      nonComplianceReasonDisplay: Self.reason,
      credential: Self.credential,
      reportEvidence: .presentation(PresentationActivityEvidence(
        authorizationRequestJwt: "request",
        createdAt: presentation.createdAt,
        presentedCredentialIssuerDid: presentation.issuerDid))))
    #expect(actorDisplayRenderer.verifierDisplaysRequestObjectReceivedRequestObject == presentation.requestObject)
    #expect(complianceReader.callAsFunctionStatementActorDidReceivedArguments?.statement == presentation.complianceStatement)
    #expect(complianceReader.callAsFunctionStatementActorDidReceivedArguments?.actorDid == presentation.verifierDid)
    #expect(claimsResolver.callAsFunctionRequestObjectBatchItemIdReceivedArguments?.requestObject == presentation.requestObject)
    #expect(claimsResolver.callAsFunctionRequestObjectBatchItemIdReceivedArguments?.batchItemId == presentation.presentedItemId)
    #expect(credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusReceivedArguments?.batchItemId == presentation.presentedItemId)
    #expect(credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusReceivedArguments?.claimPaths == Self.claimPaths)
    #expect(credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusReceivedArguments?.status == .suspended)
  }

  @Test
  func callAsFunction_checkAppPresentation_isTrustedAndCompliantWithoutReadingTheStatement() async throws {
    repository.getDetailReturnValue = .presentation(PresentationActivityRecord.Mock.default)
    checkAppDetector.callAsFunctionReturnValue = true

    let detail = try await useCase(UUID())

    #expect(detail.actorTrust == .trustedCheckApp)
    #expect(detail.actorCompliance == .compliant)
    #expect(detail.nonComplianceReasonDisplay == nil)
    #expect(complianceReader.callAsFunctionStatementActorDidCallsCount == 0)
    #expect(checkAppDetector.callAsFunctionReceivedRequestObject == PresentationActivityRecord.Mock.default.requestObject)
  }

  @Test
  func callAsFunction_presentationWithoutRequestObject_throws() async {
    repository.getDetailReturnValue = .presentation(PresentationActivityRecord.Mock.create(requestObject: nil))

    await #expect(throws: GetActivityDetailError.requestObjectNotFound) {
      try await useCase(UUID())
    }
  }

  @Test
  func callAsFunction_presentationWithoutItem_throws() async {
    repository.getDetailReturnValue = .presentation(PresentationActivityRecord.Mock.create(presentedItemId: nil))

    await #expect(throws: GetActivityDetailError.credentialItemNotFound) {
      try await useCase(UUID())
    }
  }

  @Test
  func callAsFunction_requestObjectDoesNotDecode_throws() async {
    repository.getDetailReturnValue = .presentation(PresentationActivityRecord.Mock.default)
    checkAppDetector.callAsFunctionThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(UUID())
    }
  }

  @Test
  func callAsFunction_claimsCannotBeResolved_throws() async {
    repository.getDetailReturnValue = .presentation(PresentationActivityRecord.Mock.default)
    claimsResolver.callAsFunctionRequestObjectBatchItemIdThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(UUID())
    }
  }

  @Test
  func callAsFunction_credentialCannotBeRendered_throws() async {
    credentialRenderer.callAsFunctionBatchItemIdClaimPathsStatusThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(UUID())
    }
  }

  @Test
  func callAsFunction_repositoryFails_throws() async {
    repository.getDetailThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(UUID())
    }
  }

  // MARK: Private

  private static let claimPaths: [ClaimsPathPointer] = [[.string("given_name")]]
  private static let actorDisplay = ActivityActorDisplay(name: "Actor", locale: "en-CH")
  private static let reason = NonComplianceReasonDisplay(locale: "en-CH", reason: "reason")
  private static let notCompliant = ActivityActorCompliance(status: .notCompliant, reasons: [reason])
  private static let credential = ActivityDetailCredential.Mock.default
  private static let issuance = IssuanceActivityRecord.Mock.create(status: .revoked)

  private let repository: ActivityRepositoryProtocolSpy
  private let actorDisplayRenderer: ActivityActorDisplayRendererProtocolSpy
  private let credentialRenderer: ActivityCredentialRendererProtocolSpy
  private let claimsResolver: PresentedClaimsResolverProtocolSpy
  private let complianceReader: ActorComplianceReaderProtocolSpy
  private let checkAppDetector: CheckAppRequestDetectorProtocolSpy
  private let useCase: GetActivityDetailUseCase
}
