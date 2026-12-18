import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnalytics
@testable import BITAnyCredentialFormat
@testable import BITClaimsPathPointer
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

@Suite(.container)
struct GetCompatibleCredentialsUseCaseTests {

  // MARK: Lifecycle

  init() throws {
    query = try #require(AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery.payload.dcqlQuery)
    let analytics = AnalyticsProtocolSpy()
    let credentialRepository = CredentialRepositoryProtocolSpy()
    let credentialRenderer = CredentialRendererProtocolSpy()
    credentialRenderer.renderWithClaimsDecodingClosure = { credential, _ in Self.rendered(credential) }
    let dcqlCredentialMatcherSpy = DcqlCredentialMatcherProtocolSpy()
    let checkAndUpdateCredentialStatusUseCase = CheckAndUpdateCredentialStatusUseCaseProtocolSpy()
    checkAndUpdateCredentialStatusUseCase.callAsFunctionClosure = { $0 }

    self.analytics = analytics
    self.credentialRepository = credentialRepository
    self.credentialRenderer = credentialRenderer
    self.dcqlCredentialMatcherSpy = dcqlCredentialMatcherSpy
    self.checkAndUpdateCredentialStatusUseCase = checkAndUpdateCredentialStatusUseCase

    Container.shared.analytics.register { analytics }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.credentialRenderer.register { credentialRenderer }
    Container.shared.dcqlCredentialMatcher.register { dcqlCredentialMatcherSpy }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCase }

    useCase = GetCompatibleCredentialsUseCase()

    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = mockCredentials
    dcqlCredentialMatcherSpy.matchCredentialsWithClosure = { credentials, _ in Self.matches(credentials) }
  }

  // MARK: Internal

  @Test
  func callAsFunction_rendersMatchesOnly() async throws {
    dcqlCredentialMatcherSpy.matchCredentialsWithClosure = { credentials, _ in
      Self.matches(credentials.filter { $0.id == VerifiableCredential.Mock.sample.id })
    }

    let credentials = try await useCase(using: query)

    #expect(credentialRenderer.renderWithClaimsDecodingReceivedInvocations.map(\.credential.id) == [VerifiableCredential.Mock.sample.id])
    #expect(credentials.map(\.credential.id) == [VerifiableCredential.Mock.sample.id])
  }

  @Test
  func callAsFunction_rendersTheCardAndTheClaimsOfEveryMatchInOnePass() async throws {
    let credentials = try await useCase(using: query)

    #expect(credentialRenderer.renderWithClaimsDecodingCallsCount == mockCredentials.count)
    #expect(!credentialRenderer.renderVerifiableCredentialCalled)
    #expect(credentialRenderer.renderWithClaimsDecodingReceivedInvocations.map(\.credential) == mockCredentials)
    #expect(credentials.allSatisfy { $0.credential.displays == Self.displays })
    #expect(credentials.allSatisfy { $0.credential.issuerDisplays == Self.issuerDisplays })
    #expect(credentials.allSatisfy { $0.credential.clusters == Self.clusters })
    #expect(credentials.allSatisfy { $0.presentingPaths == Self.matchingPaths && $0.dcqlQueryId == "vct" })
  }

  @Test
  func callAsFunction_claimsRenderingFailsForOneCredential_dropsItAndReturnsTheOthers() async throws {
    let failingId = VerifiableCredential.Mock.diploma.id
    credentialRenderer.renderWithClaimsDecodingClosure = { credential, _ in
      if credential.id == failingId { throw TestingError.error }
      return Self.rendered(credential)
    }

    let credentials = try await useCase(using: query)

    #expect(credentials.map(\.credential.id) == [VerifiableCredential.Mock.sample.id])
  }

  @Test
  func callAsFunction_claimsRenderingFailsForOneCredential_logsError() async throws {
    let failingId = VerifiableCredential.Mock.diploma.id
    credentialRenderer.renderWithClaimsDecodingClosure = { credential, _ in
      if credential.id == failingId { throw TestingError.error }
      return Self.rendered(credential)
    }

    _ = try await useCase(using: query)

    #expect(analytics.logErrorEventCallsCount == 1)
    let event = try #require(analytics.logErrorEventReceivedErrorEvent as? GetCompatibleCredentialsUseCase.AnalyticsErrorEvent)
    #expect(event.error() as? TestingError == .error)
  }

  @Test
  func callAsFunction_claimsRenderingFailsForEveryCredential_returnsEmpty() async throws {
    credentialRenderer.renderWithClaimsDecodingThrowableError = TestingError.error

    let credentials = try await useCase(using: query)

    #expect(credentials.isEmpty)
    #expect(analytics.logErrorEventCallsCount == mockCredentials.count)
  }

  @Test
  func callAsFunction_matchingCredentials_returnsCompatibleCredentials() async throws {
    dcqlCredentialMatcherSpy.matchCredentialsWithClosure = { credentials, _ in
      Self.matches(credentials.filter { $0.id == VerifiableCredential.Mock.sample.id }, dcqlQueryId: "pid")
    }

    let credentials = try await useCase(using: query)

    #expect(credentials == [
      CompatibleCredential(credential: Self.rendered(mockCredentials[0]), presentingPaths: Self.matchingPaths, dcqlQueryId: "pid"),
    ])
    #expect(credentialRepository.getAllAcceptedVerifiableCredentialsCalled)
    #expect(dcqlCredentialMatcherSpy.matchCredentialsWithReceivedInvocations.map(\.credentials) == [mockCredentials, [mockCredentials[0]]])
    #expect(dcqlCredentialMatcherSpy.matchCredentialsWithReceivedInvocations.allSatisfy { $0.dcqlQuery === query.query })
  }

  @Test
  func callAsFunction_noMatchingCredentials_returnsEmpty() async throws {
    dcqlCredentialMatcherSpy.matchCredentialsWithClosure = { _, _ in [] }

    let credentials = try await useCase(using: query)

    #expect(credentials.isEmpty)
    #expect(credentialRepository.getAllAcceptedVerifiableCredentialsCalled)
    #expect(dcqlCredentialMatcherSpy.matchCredentialsWithCallsCount == 1)
    #expect(!checkAndUpdateCredentialStatusUseCase.callAsFunctionCalled)
  }

  @Test
  func callAsFunction_emptyWallet() async throws {
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = []

    let credentials = try await useCase(using: query)

    #expect(credentials.isEmpty)
    #expect(credentialRepository.getAllAcceptedVerifiableCredentialsCalled)
    #expect(!dcqlCredentialMatcherSpy.matchCredentialsWithCalled)
  }

  @Test
  func callAsFunction_matcherThrows_throws() async {
    dcqlCredentialMatcherSpy.matchCredentialsWithThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase(using: query)
    }
  }

  @Test
  func callAsFunction_compatibleStatus_returnsCompatibleCredentials() async throws {
    let statuses: [CredentialStatus] = [.suspended, .unsupported, .valid, .unknown, .businessExpired]
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = statuses.map { makeCredential(status: $0) }

    let matchedCredentials = try await useCase(using: query)
    let returnedStatuses = matchedCredentials.map { $0.credential.presentableBundleItem?.status }

    let expectedOrderedStatuses: [CredentialStatus?] = [.valid, .unsupported, .unknown, .suspended, .businessExpired]
    #expect(returnedStatuses == expectedOrderedStatuses)
  }

  @Test
  func callAsFunction_incompatibleStatuses_returnsEmpty() async throws {
    let statuses: [CredentialStatus] = [.revoked, .expired, .notYetValid]
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = statuses.map { makeCredential(status: $0) }

    let credentials = try await useCase(using: query)

    #expect(credentials.isEmpty)
  }

  @Test
  func callAsFunction_checksTheStatusOfEveryMatchInOneCallBeforeRendering() async throws {
    _ = try await useCase(using: query)

    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionCallsCount == 1)
    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionReceivedCredentials?.map(\.id) == mockCredentials.map(\.id))
  }

  @Test
  func callAsFunction_statusCheckReselectsTheItem_checksOnceAndPresentsTheNewlySelectedItem() async throws {
    let credential = makeCredential(items: [BundleItem(payload: Data("first".utf8)), BundleItem(payload: Data("second".utf8))])
    let second = credential.bundleItems[1]
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [credential]
    checkAndUpdateCredentialStatusUseCase.callAsFunctionClosure = { credentials in
      credentials.map { checked in
        var updated = checked
        updated.bundleItems[0].status = .revoked
        updated.bundleItems[1].status = .valid
        updated.nextPresentableBundleItemId = second.id
        return updated
      }
    }

    let credentials = try await useCase(using: query)

    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionCallsCount == 1)
    #expect(dcqlCredentialMatcherSpy.matchCredentialsWithReceivedInvocations.last?.credentials.map(\.presentableBundleItem?.id) == [second.id])
    #expect(credentials.map(\.presentedItem?.id) == [second.id])
    #expect(credentials.map(\.presentedItem?.status) == [.valid])
    #expect(credentialRenderer.renderWithClaimsDecodingReceivedInvocations.map(\.bundleItem?.id) == [second.id])
  }

  @Test
  func callAsFunction_decodesTheClaimsOfTheItemItWillPresent() async throws {
    let credential = makeCredential(items: [BundleItem(payload: Data("first".utf8)), BundleItem(payload: Data("second".utf8))])
    let second = credential.bundleItems[1]
    var presentingSecond = credential
    presentingSecond.nextPresentableBundleItemId = second.id
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [presentingSecond]

    let credentials = try await useCase(using: query)

    #expect(credentialRenderer.renderWithClaimsDecodingReceivedInvocations.map(\.bundleItem) == [second])
    #expect(credentials.map(\.presentedItem) == [second])
  }

  @Test
  func callAsFunction_revokedBatch_checksOnceAndDropsIt() async throws {
    let credential = makeCredential(items: (0..<3).map { BundleItem(payload: Data("item-\($0)".utf8)) })
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [credential]
    checkAndUpdateCredentialStatusUseCase.callAsFunctionClosure = { credentials in
      credentials.map { checked in
        var updated = checked
        for index in updated.bundleItems.indices {
          updated.bundleItems[index].status = .revoked
        }
        return updated
      }
    }

    let credentials = try await useCase(using: query)

    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionCallsCount == 1)
    #expect(dcqlCredentialMatcherSpy.matchCredentialsWithCallsCount == 1)
    #expect(credentials.isEmpty)
    #expect(!credentialRenderer.renderWithClaimsDecodingCalled)
  }

  @Test
  func callAsFunction_statusCheckKeepsTheSelectedItem_checksItOnce() async throws {
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [mockCredentials[0]]

    _ = try await useCase(using: query)

    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  func callAsFunction_statusCheckRevokesTheCredential_dropsItBeforeRendering() async throws {
    checkAndUpdateCredentialStatusUseCase.callAsFunctionClosure = { credentials in
      credentials.map { checked in
        var updated = checked
        for index in updated.bundleItems.indices {
          updated.bundleItems[index].status = .revoked
        }
        return updated
      }
    }

    let credentials = try await useCase(using: query)

    #expect(credentials.isEmpty)
    #expect(!credentialRenderer.renderWithClaimsDecodingCalled)
  }

  @Test
  func callAsFunction_statusCheckFails_presentsWithTheStoredState() async throws {
    checkAndUpdateCredentialStatusUseCase.callAsFunctionThrowableError = TestingError.error

    let credentials = try await useCase(using: query)

    #expect(credentials.count == mockCredentials.count)
  }

  @Test
  func callAsFunction_credentialMatchingSeveralQueries_checksItOnceAndReturnsEveryMatch() async throws {
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [mockCredentials[0]]
    dcqlCredentialMatcherSpy.matchCredentialsWithClosure = { credentials, _ in
      Self.matches(credentials, dcqlQueryId: "pid") + Self.matches(credentials, dcqlQueryId: "vct")
    }

    let credentials = try await useCase(using: query)

    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionCallsCount == 1)
    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionReceivedCredentials?.map(\.id) == [mockCredentials[0].id])
    #expect(dcqlCredentialMatcherSpy.matchCredentialsWithReceivedInvocations.last?.credentials.count == 1)
    #expect(credentials.map(\.dcqlQueryId) == ["pid", "vct"])
  }

  @Test
  func callAsFunction_noPresentableItem_isNotMatched() async throws {
    var credential = makeCredential()
    credential.nextPresentableBundleItemId = nil
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [credential]

    let credentials = try await useCase(using: query)

    #expect(credentials.isEmpty)
    #expect(!dcqlCredentialMatcherSpy.matchCredentialsWithCalled)
  }

  // MARK: Private

  private static let displays = CredentialDisplay.Mock.arraySample
  private static let issuerDisplays = [CredentialIssuerDisplay(locale: "en", name: "Issuer name", image: nil)]
  private static let clusters = [CredentialClaimCluster.Mock.singleLevel]

  private static let matchingPaths: [ClaimsPathPointer] = [[.string("firstName")], [.string("lastName")]]

  private let query: DcqlQuery
  private let mockCredentials: [VerifiableCredential] = [.Mock.sample, .Mock.diploma].map(Self.unrendered)

  private let analytics: AnalyticsProtocolSpy
  private let credentialRepository: CredentialRepositoryProtocolSpy
  private let dcqlCredentialMatcherSpy: DcqlCredentialMatcherProtocolSpy
  private let credentialRenderer: CredentialRendererProtocolSpy
  private let checkAndUpdateCredentialStatusUseCase: CheckAndUpdateCredentialStatusUseCaseProtocolSpy

  private let useCase: GetCompatibleCredentialsUseCase

  private static func matches(_ credentials: [VerifiableCredential], dcqlQueryId: String = "vct") -> [CompatibleCredential] {
    credentials.map { CompatibleCredential(credential: $0, presentingPaths: matchingPaths, dcqlQueryId: dcqlQueryId) }
  }

  private static func rendered(_ credential: VerifiableCredential) -> VerifiableCredential {
    var credential = credential
    credential.displays = displays
    credential.issuerDisplays = issuerDisplays
    credential.clusters = clusters
    return credential
  }

  private static func unrendered(_ credential: VerifiableCredential) -> VerifiableCredential {
    var credential = credential
    credential.displays = []
    credential.issuerDisplays = []
    return credential
  }

  private func makeCredential(items: [BundleItem]) -> VerifiableCredential {
    var credential = Self.unrendered(.Mock.sample)
    credential.bundleItems = items
    credential.nextPresentableBundleItemId = items.first?.id
    return credential
  }

  private func makeCredential(status: CredentialStatus = .valid) -> VerifiableCredential {
    var credential = Self.unrendered(.Mock.sample)
    credential.id = UUID()
    if let bundleItemIndex = credential.bundleItems.firstIndex(where: { $0.id == credential.nextPresentableBundleItemId }) {
      credential.bundleItems[bundleItemIndex].status = status
    }
    return credential
  }
}
