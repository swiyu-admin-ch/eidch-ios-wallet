// swiftlint:disable force_unwrapping
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCore
@testable import BITCredential
@testable import BITInvitation
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

@Suite(.container) @MainActor
struct ProcessInvitationUseCaseTests {

  // MARK: Lifecycle

  init() {
    Container.shared.reset()
    let parseInvitationUseCase = ParseInvitationUseCaseProtocolSpy()
    let prepareCredentialIssuanceUseCase = PrepareCredentialIssuanceUseCaseProtocolSpy()
    let fetchAuthorizationRequestUseCase = FetchAuthorizationRequestUseCaseProtocolSpy()
    let processProximityEngagementUseCase = ProcessProximityEngagementUseCaseProtocolSpy()
    self.parseInvitationUseCase = parseInvitationUseCase
    self.prepareCredentialIssuanceUseCase = prepareCredentialIssuanceUseCase
    self.fetchAuthorizationRequestUseCase = fetchAuthorizationRequestUseCase
    self.processProximityEngagementUseCase = processProximityEngagementUseCase

    Container.shared.parseInvitationUseCase.register { parseInvitationUseCase }
    Container.shared.prepareCredentialIssuanceUseCase.register { prepareCredentialIssuanceUseCase }
    Container.shared.fetchAuthorizationRequestUseCase.register { fetchAuthorizationRequestUseCase }
    Container.shared.processProximityEngagementUseCase.register { processProximityEngagementUseCase }
    useCase = ProcessInvitationUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_credentialOffer_returnsPreparedIssuance() async throws {
    let context = CredentialIssuanceContext.Mock.sample
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(CredentialOffer.Mock.sample)
    prepareCredentialIssuanceUseCase.callAsFunctionOfferReturnValue = context

    let result = try await useCase(url: Self.offerURL)

    guard case .credentialOffer(let receivedContext) = result else {
      Issue.record("Expected credential offer")
      return
    }
    #expect(parseInvitationUseCase.callAsFunctionUrlReceivedUrl == Self.offerURL)
    #expect(prepareCredentialIssuanceUseCase.callAsFunctionOfferCallsCount == 1)
    #expect(prepareCredentialIssuanceUseCase.callAsFunctionOfferReceivedOffer == CredentialOffer.Mock.sample)
  }

  @Test
  func callAsFunction_prepareThrows_throws() async {
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .credentialOffer(CredentialOffer.Mock.sample)
    prepareCredentialIssuanceUseCase.callAsFunctionOfferThrowableError = GovernanceError.unauthorizedIssuance

    await #expect(throws: GovernanceError.unauthorizedIssuance) {
      _ = try await useCase(url: Self.offerURL)
    }
  }

  @Test
  func callAsFunction_presentation_returnsRequest() async throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation
    fetchAuthorizationRequestUseCase.callAsFunctionUrlReturnValue = context

    let result = try await useCase(url: Self.presentationURL)

    guard case .presentation(let receivedContext) = result else {
      Issue.record("Expected presentation request")
      return
    }
    #expect(receivedContext == context)
    #expect(fetchAuthorizationRequestUseCase.callAsFunctionUrlReceivedUrl == Self.presentationURL)
    #expect(!prepareCredentialIssuanceUseCase.callAsFunctionOfferCalled)
  }

  @Test
  func callAsFunction_fetchPresentationThrows_throws() async {
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .presentation
    fetchAuthorizationRequestUseCase.callAsFunctionUrlThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(url: Self.presentationURL)
    }
  }

  @Test
  func callAsFunction_proximity_returnsRequest() async throws {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSampleProximity
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .proximityEngagement
    processProximityEngagementUseCase.callAsFunctionUrlReturnValue = .presentation(context)

    let result = try await useCase(url: Self.proximityURL)

    guard case .presentation(let receivedContext) = result else {
      Issue.record("Expected presentation request")
      return
    }
    #expect(receivedContext == context)
    #expect(processProximityEngagementUseCase.callAsFunctionUrlReceivedUrl == Self.proximityURL)
  }

  @Test
  func callAsFunction_proximity_bluetoothPermission() async throws {
    parseInvitationUseCase.callAsFunctionUrlReturnValue = .proximityEngagement
    processProximityEngagementUseCase.callAsFunctionUrlReturnValue = .bluetoothPermissionRequired

    let result = try await useCase(url: Self.proximityURL)

    guard case .bluetoothPermissionRequired = result else {
      Issue.record("Expected Bluetooth permission request")
      return
    }
  }

  @Test
  func callAsFunction_parseThrows_throwsWithoutProcessing() async {
    parseInvitationUseCase.callAsFunctionUrlThrowableError = ProcessInvitationUseCaseError.wrongScheme

    await #expect(throws: ProcessInvitationUseCaseError.wrongScheme) {
      _ = try await useCase(url: Self.offerURL)
    }
    #expect(!prepareCredentialIssuanceUseCase.callAsFunctionOfferCalled)
    #expect(!fetchAuthorizationRequestUseCase.callAsFunctionUrlCalled)
    #expect(!processProximityEngagementUseCase.callAsFunctionUrlCalled)
  }

  // MARK: Private

  private static let offerURL = URL(string: "openid-credential-offer://url")!
  private static let presentationURL = URL(string: "openid4vp://url")!
  private static let proximityURL = URL(string: "mdoc://url")!

  private let useCase: ProcessInvitationUseCase
  private let parseInvitationUseCase: ParseInvitationUseCaseProtocolSpy
  private let prepareCredentialIssuanceUseCase: PrepareCredentialIssuanceUseCaseProtocolSpy
  private let fetchAuthorizationRequestUseCase: FetchAuthorizationRequestUseCaseProtocolSpy
  private let processProximityEngagementUseCase: ProcessProximityEngagementUseCaseProtocolSpy
}
