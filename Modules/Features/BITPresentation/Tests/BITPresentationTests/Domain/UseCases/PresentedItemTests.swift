import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITAnalytics
@testable import BITAnyCredentialFormat
@testable import BITAppAuth
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITLocalAuthentication
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore
@testable import BITVault

// MARK: - PresentedItemTests

@Suite(.container)
struct PresentedItemTests {

  // MARK: Lifecycle

  init() {
    var credential = VerifiableCredential.Mock.sample
    let presentedItem = BundleItem(payload: Data("presented payload".utf8), status: .valid)
    credential.bundleItems.append(presentedItem)
    credential.nextPresentableBundleItemId = presentedItem.id
    self.presentedItem = presentedItem

    let credentialRepository = CredentialRepositoryProtocolSpy()
    let dcqlCredentialMatcher = DcqlCredentialMatcherProtocolSpy()
    let checkAndUpdateCredentialStatusUseCase = CheckAndUpdateCredentialStatusUseCaseProtocolSpy()
    let credentialRenderer = CredentialRendererProtocolSpy()
    let userSession = SessionSpy()
    let createAnyCredentialUseCase = CreateAnyCredentialUseCaseProtocolSpy()
    let anyVpTokenGenerator = AnyVpTokenGeneratorProtocolSpy()
    let openID4VPRepository = OpenID4VPRepositoryProtocolSpy()
    let authorizationResponseEncryptionGenerator = AuthorizationResponseEncryptionGeneratorProtocolSpy()
    let presentationRepository = PresentationRepositoryProtocolSpy()
    let activityRepository = ActivityRepositoryProtocolSpy()
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [credential]
    dcqlCredentialMatcher.matchCredentialsWithClosure = { credentials, _ in
      credentials.map { CompatibleCredential(credential: $0, presentingPaths: [], dcqlQueryId: "pid") }
    }
    checkAndUpdateCredentialStatusUseCase.callAsFunctionClosure = { $0 }
    credentialRenderer.renderWithClaimsDecodingClosure = { credential, _ in credential }
    userSession.isLoggedIn = true
    userSession.context = LAContextProtocolSpy()
    createAnyCredentialUseCase.executeFromFormatReturnValue = AnyCredentialSpy()
    anyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginReturnValue = "vpToken"
    authorizationResponseEncryptionGenerator.callAsFunctionForReturnValue = AuthorizationResponseEncryption(jwk: .Mock.validSample, algorithm: .A256GCM)
    activityRepository.isActivityHistoryEnabledReturnValue = true

    Container.shared.analytics.register { AnalyticsProtocolSpy() }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.dcqlCredentialMatcher.register { dcqlCredentialMatcher }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCase }
    Container.shared.credentialRenderer.register { credentialRenderer }
    Container.shared.keyManager.register { KeyManagerProtocolSpy() }
    Container.shared.userSession.register { userSession }
    Container.shared.createAnyCredentialUseCase.register { createAnyCredentialUseCase }
    Container.shared.anyVpTokenGenerator.register { anyVpTokenGenerator }
    Container.shared.openID4VPRepository.register { openID4VPRepository }
    Container.shared.authorizationResponseEncryptionGenerator.register { authorizationResponseEncryptionGenerator }
    Container.shared.presentationRepository.register { presentationRepository }
    Container.shared.activityRepository.register { activityRepository }

    self.credentialRenderer = credentialRenderer
    self.createAnyCredentialUseCase = createAnyCredentialUseCase
    self.presentationRepository = presentationRepository
  }

  // MARK: Internal

  @Test
  func theItemDecodedOnConsentIsTheItemSentAndTheItemLinkedToThePresentation() async throws {
    let authorizationRequestJWS = AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery
    let query = try #require(authorizationRequestJWS.payload.dcqlQuery)
    let compatibleCredentials = try await GetCompatibleCredentialsUseCase()(using: query)
    let context = AuthorizationRequestContext(authorizationRequestJWS: authorizationRequestJWS, compatibleCredentials: compatibleCredentials)

    try await SubmitPresentationUseCase().execute(context: context).collect()

    let decodedItem = try #require(credentialRenderer.renderWithClaimsDecodingReceivedArguments?.bundleItem)
    let sentPayload = try #require(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.payload)
    let linkedItemIds = try #require(presentationRepository.recordAcceptanceReceivedPresentation?.batchItemIds)
    #expect(decodedItem == presentedItem)
    #expect(sentPayload == decodedItem.payload)
    #expect(linkedItemIds == [decodedItem.id])
  }

  // MARK: Private

  private let presentedItem: BundleItem
  private let credentialRenderer: CredentialRendererProtocolSpy
  private let createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy
  private let presentationRepository: PresentationRepositoryProtocolSpy
}
