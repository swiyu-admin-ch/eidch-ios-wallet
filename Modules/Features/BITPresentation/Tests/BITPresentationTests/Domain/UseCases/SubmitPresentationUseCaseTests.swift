import BITNetworking
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

// MARK: - SubmitPresentationUseCaseTests

@Suite(.container)
struct SubmitPresentationUseCaseTests {

  // MARK: Lifecycle

  init() {
    let repository = OpenID4VPRepositoryProtocolSpy()
    let authorizationResponseBodyGenerator = AuthorizationResponseBodyGeneratorProtocolSpy()
    let authorizationResponseEncryptionGenerator = AuthorizationResponseEncryptionGeneratorProtocolSpy()
    let proximityRepository = ProximityPresentationRepositoryProtocolSpy()
    let presentationRepository = PresentationRepositoryProtocolSpy()
    let activityRepository = ActivityRepositoryProtocolSpy()
    authorizationResponseBodyGenerator.callAsFunctionForAuthorizationRequestWithOriginReturnValue = Self.authorizationResponse
    authorizationResponseEncryptionGenerator.callAsFunctionForReturnValue = Self.encryption
    repository.submitAuthorizationResponseToEncryptionReturnValue = Self.redirect
    proximityRepository.submitAuthorizationResponseReturnValue = .just(.success)
    activityRepository.isActivityHistoryEnabledReturnValue = true

    Container.shared.openID4VPRepository.register { repository }
    Container.shared.authorizationResponseBodyGenerator.register { authorizationResponseBodyGenerator }
    Container.shared.authorizationResponseEncryptionGenerator.register { authorizationResponseEncryptionGenerator }
    Container.shared.proximityPresentationRepository.register { proximityRepository }
    Container.shared.presentationRepository.register { presentationRepository }
    Container.shared.activityRepository.register { activityRepository }

    self.repository = repository
    self.authorizationResponseBodyGenerator = authorizationResponseBodyGenerator
    self.authorizationResponseEncryptionGenerator = authorizationResponseEncryptionGenerator
    self.proximityRepository = proximityRepository
    self.presentationRepository = presentationRepository
    self.activityRepository = activityRepository
    useCase = SubmitPresentationUseCase()
  }

  // MARK: Internal

  @Test
  func execute_network_submitsTheResponse() async throws {
    let context = makeContext()

    let events = try await useCase.execute(context: context).collect()

    #expect(events == [.success(Self.redirect)])
    #expect(authorizationResponseBodyGenerator.callAsFunctionForAuthorizationRequestWithOriginReceivedArguments?.compatibleCredential == credential)
    #expect(authorizationResponseBodyGenerator.callAsFunctionForAuthorizationRequestWithOriginReceivedArguments?.authorizationRequest == context.authorizationRequest)
    #expect(authorizationResponseEncryptionGenerator.callAsFunctionForReceivedClientMetadata == context.authorizationRequest.clientMetadata)
    #expect(repository.submitAuthorizationResponseToEncryptionReceivedArguments?.authorizationResponse == Self.authorizationResponse)
    #expect(repository.submitAuthorizationResponseToEncryptionReceivedArguments?.url == context.authorizationRequest.responseUri)
    #expect(repository.submitAuthorizationResponseToEncryptionReceivedArguments?.encryption == Self.encryption)
  }

  @Test
  func execute_countsAndRecordsTheAcceptedPresentationOfThePresentedItem() async throws {
    let context = makeContext()

    try await useCase.execute(context: context).collect()

    let presentedItem = try #require(credential.presentedItem)
    let presentation = try #require(presentationRepository.recordAcceptanceReceivedPresentation)
    #expect(presentationRepository.countPresentationOfCallsCount == 1)
    #expect(presentationRepository.countPresentationOfReceivedBatchItemIds == [presentedItem.id])
    #expect(presentationRepository.recordAcceptanceCallsCount == 1)
    #expect(presentation == PresentationRecord(
      id: presentation.id,
      verifierDid: context.authorizationRequest.clientIdentifier.clientId,
      batchItemIds: [presentedItem.id],
      requestObject: Data(context.authorizationRequestJWS.rawJWS.utf8)))
    #expect(!presentationRepository.recordDeclineCalled)
    #expect(!presentationRepository.deleteCalled)
  }

  @Test
  func execute_recordsTheComplianceStatementOfTheContext() async throws {
    let context = makeContext()
    context.nonComplianceStatement = Data("statement".utf8)

    try await useCase.execute(context: context).collect()

    #expect(presentationRepository.recordAcceptanceReceivedPresentation?.complianceStatement == Data("statement".utf8))
  }

  @Test
  func execute_recordsThePresentationBeforeSubmitting() async throws {
    let presentationRepository = presentationRepository
    repository.submitAuthorizationResponseToEncryptionClosure = { _, _, _ in
      #expect(presentationRepository.countPresentationOfCalled)
      #expect(presentationRepository.recordAcceptanceCalled)
      return Self.redirect
    }

    try await useCase.execute(context: makeContext()).collect()

    #expect(repository.submitAuthorizationResponseToEncryptionCalled)
  }

  @Test
  func execute_historyDisabled_countsThePresentationWithoutRecordingIt() async throws {
    activityRepository.isActivityHistoryEnabledReturnValue = false

    try await useCase.execute(context: makeContext()).collect()

    #expect(presentationRepository.countPresentationOfCallsCount == 1)
    #expect(!presentationRepository.recordAcceptanceCalled)
  }

  @Test
  func execute_historySettingUnreadable_countsThePresentationWithoutRecordingItAndSubmits() async throws {
    activityRepository.isActivityHistoryEnabledThrowableError = TestingError.error

    let events = try await useCase.execute(context: makeContext()).collect()

    #expect(events == [.success(Self.redirect)])
    #expect(presentationRepository.countPresentationOfCallsCount == 1)
    #expect(!presentationRepository.recordAcceptanceCalled)
  }

  @Test
  func execute_historyDisabledAndConnectionError_hasNothingToRemove() async throws {
    activityRepository.isActivityHistoryEnabledReturnValue = false
    repository.submitAuthorizationResponseToEncryptionThrowableError = NetworkError(status: .noConnection)

    await #expect(throws: NetworkError.self) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(presentationRepository.countPresentationOfCallsCount == 1)
    #expect(!presentationRepository.deleteCalled)
  }

  @Test(arguments: [NetworkErrorStatus.hostnameNotFound, .noConnection, .timeout, .unknown(message: nil)])
  func execute_connectionError_removesThePresentationAndKeepsTheCount(status: NetworkErrorStatus) async throws {
    repository.submitAuthorizationResponseToEncryptionThrowableError = NetworkError(status: status)

    await #expect(throws: NetworkError.self) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(presentationRepository.countPresentationOfCallsCount == 1)
    #expect(presentationRepository.deleteCallsCount == 1)
    #expect(presentationRepository.deleteReceivedId == presentationRepository.recordAcceptanceReceivedPresentation?.id)
  }

  @Test
  func execute_encryptionFails_neitherRecordsNorSubmits() async throws {
    authorizationResponseEncryptionGenerator.callAsFunctionForThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(!presentationRepository.countPresentationOfCalled)
    #expect(!presentationRepository.recordAcceptanceCalled)
    #expect(!repository.submitAuthorizationResponseToEncryptionCalled)
    #expect(!presentationRepository.deleteCalled)
  }

  @Test
  func execute_removingThePresentationFails_throwsTheSubmitError() async throws {
    repository.submitAuthorizationResponseToEncryptionThrowableError = NetworkError(status: .timeout)
    presentationRepository.deleteThrowableError = TestingError.error

    await #expect {
      try await useCase.execute(context: makeContext()).collect()
    } throws: { error in
      (error as? NetworkError)?.status == .timeout
    }
  }

  @Test
  func execute_verifierRejectsTheResponse_keepsThePresentation() async throws {
    repository.submitAuthorizationResponseToEncryptionThrowableError = NetworkError(status: .badRequest)

    await #expect(throws: NetworkError.self) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(presentationRepository.recordAcceptanceCallsCount == 1)
    #expect(!presentationRepository.deleteCalled)
  }

  @Test
  func execute_invalidRedirect_keepsThePresentation() async throws {
    repository.submitAuthorizationResponseToEncryptionThrowableError = PresentationResponseValidationError.invalidRedirectUri

    await #expect(throws: PresentationResponseValidationError.invalidRedirectUri) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(!presentationRepository.deleteCalled)
  }

  @Test
  func execute_countingFails_neitherRecordsNorSubmits() async throws {
    presentationRepository.countPresentationOfThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(!presentationRepository.recordAcceptanceCalled)
    #expect(!repository.submitAuthorizationResponseToEncryptionCalled)
  }

  @Test
  func execute_recordingFails_doesNotSubmit() async throws {
    presentationRepository.recordAcceptanceThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(!repository.submitAuthorizationResponseToEncryptionCalled)
    #expect(!presentationRepository.deleteCalled)
  }

  @Test
  func execute_generatorFails_neitherRecordsNorSubmits() async throws {
    authorizationResponseBodyGenerator.callAsFunctionForAuthorizationRequestWithOriginThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase.execute(context: makeContext()).collect()
    }

    #expect(!presentationRepository.countPresentationOfCalled)
    #expect(!presentationRepository.recordAcceptanceCalled)
    #expect(!repository.submitAuthorizationResponseToEncryptionCalled)
  }

  @Test
  func execute_noSelectedCredential_throwsMissingSelectedCredential() async throws {
    let context = makeContext()
    context.selectedCredential = nil

    await #expect(throws: SubmitPresentationUseCaseError.missingSelectedCredential) {
      try await useCase.execute(context: context).collect()
    }

    #expect(!presentationRepository.countPresentationOfCalled)
    #expect(!presentationRepository.recordAcceptanceCalled)
    #expect(!repository.submitAuthorizationResponseToEncryptionCalled)
  }

  @Test
  func execute_noPresentedItem_throwsMissingPresentedItem() async throws {
    var withoutPresentableItem = credential.credential
    withoutPresentableItem.nextPresentableBundleItemId = nil
    let context = makeContext(selecting: CompatibleCredential(credential: withoutPresentableItem, presentingPaths: []))

    await #expect(throws: SubmitPresentationUseCaseError.missingPresentedItem) {
      try await useCase.execute(context: context).collect()
    }

    #expect(!authorizationResponseBodyGenerator.callAsFunctionForAuthorizationRequestWithOriginCalled)
    #expect(!presentationRepository.countPresentationOfCalled)
    #expect(!presentationRepository.recordAcceptanceCalled)
    #expect(!repository.submitAuthorizationResponseToEncryptionCalled)
  }

  @Test
  func execute_proximity_submitsOverProximityAndRecordsThePresentation() async throws {
    let events = try await useCase.execute(context: makeContext(transport: .proximity)).collect()

    #expect(events == [.success(nil)])
    #expect(proximityRepository.submitAuthorizationResponseCallsCount == 1)
    #expect(!repository.submitAuthorizationResponseToEncryptionCalled)
    #expect(!authorizationResponseEncryptionGenerator.callAsFunctionForCalled)
    #expect(presentationRepository.countPresentationOfCallsCount == 1)
    #expect(presentationRepository.recordAcceptanceCallsCount == 1)
    #expect(!presentationRepository.deleteCalled)
  }

  @Test
  func execute_proximityFails_removesThePresentation() async throws {
    proximityRepository.submitAuthorizationResponseReturnValue = .fail(TestingError.error)

    await #expect(throws: TestingError.error) {
      try await useCase.execute(context: makeContext(transport: .proximity)).collect()
    }

    #expect(presentationRepository.deleteReceivedId == presentationRepository.recordAcceptanceReceivedPresentation?.id)
  }

  // MARK: Private

  private static let redirect = PresentationResponse(redirectUri: URL(string: "https://verifier.ch"))
  private static let authorizationResponse = AuthorizationResponse(vpToken: ["id": ["token"]])
  private static let encryption = AuthorizationResponseEncryption(jwk: .Mock.validSample, algorithm: .A256GCM)

  private let credential = CompatibleCredential.Mock.BIT
  private let repository: OpenID4VPRepositoryProtocolSpy
  private let authorizationResponseBodyGenerator: AuthorizationResponseBodyGeneratorProtocolSpy
  private let authorizationResponseEncryptionGenerator: AuthorizationResponseEncryptionGeneratorProtocolSpy
  private let proximityRepository: ProximityPresentationRepositoryProtocolSpy
  private let presentationRepository: PresentationRepositoryProtocolSpy
  private let activityRepository: ActivityRepositoryProtocolSpy
  private let useCase: SubmitPresentationUseCase

  private func makeContext(selecting selectedCredential: CompatibleCredential? = nil, transport: PresentationTransport = .network) -> AuthorizationRequestContext {
    let jws = transport == .proximity ? AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT : AuthorizationRequestJWS.Mock.sample
    let context = AuthorizationRequestContext(authorizationRequestJWS: jws, compatibleCredentials: [credential], transport: transport)
    context.selectedCredential = selectedCredential ?? credential
    return context
  }
}
