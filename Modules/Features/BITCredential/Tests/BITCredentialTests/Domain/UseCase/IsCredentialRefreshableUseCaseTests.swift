import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITJWT
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct IsCredentialRefreshableUseCaseTests {

  // MARK: Lifecycle

  init() {
    var credential = VerifiableCredential.Mock.sample
    credential.issuerUrl = Self.metadataJwsMock.payload.credentialIssuerMetadata.credentialIssuer
    credential.selectedConfigurationId = CredentialIssuerMetadataWrapper.Mock.sample.credentialConfigurationId
    credential.authentication = CredentialAuthentication.Mock.sample

    let fetchMetadataUseCase = FetchMetadataUseCaseProtocolSpy()
    fetchMetadataUseCase.callAsFunctionForReturnValue = Self.metadataJwsMock

    self.credential = credential
    self.fetchMetadataUseCase = fetchMetadataUseCase

    Container.shared.fetchMetadataUseCase.register { fetchMetadataUseCase }
    useCase = IsCredentialRefreshableUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_refreshEnabled_returnsTrue() async throws {
    fetchMetadataUseCase.callAsFunctionForReturnValue = CredentialIssuerMetadataJWT.Mock.sample(credentialRefreshDisabled: false)

    let isRefreshable = try await useCase(credential)

    #expect(isRefreshable)
    #expect(fetchMetadataUseCase.callAsFunctionForCallsCount == 1)
    #expect(fetchMetadataUseCase.callAsFunctionForReceivedIssuerURL == credential.issuerUrl)
  }

  @Test
  func callAsFunction_refreshDisabled_returnsFalse() async throws {
    fetchMetadataUseCase.callAsFunctionForReturnValue = CredentialIssuerMetadataJWT.Mock.sample(credentialRefreshDisabled: true)

    let isRefreshable = try await useCase(credential)

    #expect(!isRefreshable)
  }

  @Test
  func callAsFunction_configurationNotFound_returnsTrue() async throws {
    var credential = credential
    credential.selectedConfigurationId = "unknown-configuration-id"
    fetchMetadataUseCase.callAsFunctionForReturnValue = CredentialIssuerMetadataJWT.Mock.sample(credentialRefreshDisabled: true)

    let isRefreshable = try await useCase(credential)

    #expect(isRefreshable)
  }

  @Test
  func callAsFunction_withoutRefreshToken_returnsFalseWithoutFetchingMetadata() async throws {
    var credential = credential
    credential.authentication = CredentialAuthentication.Mock.sampleWithoutRefreshToken

    let isRefreshable = try await useCase(credential)

    #expect(!isRefreshable)
    #expect(!fetchMetadataUseCase.callAsFunctionForCalled)
  }

  @Test
  func callAsFunction_fetchMetadataFails_throws() async throws {
    fetchMetadataUseCase.callAsFunctionForThrowableError = GovernanceError.unverifiedActor

    await #expect(throws: GovernanceError.unverifiedActor) {
      _ = try await useCase(credential)
    }
  }

  // MARK: Private

  private static let metadataJwsMock = CredentialIssuerMetadataJWT.Mock.sample

  private let credential: VerifiableCredential
  private let useCase: IsCredentialRefreshableUseCase
  private let fetchMetadataUseCase: FetchMetadataUseCaseProtocolSpy
}
