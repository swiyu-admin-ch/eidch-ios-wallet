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
struct FetchMetadataUseCaseTests {

  // MARK: Lifecycle

  init() throws {
    issuerUrl = try #require(URL(string: "https://issuer.example.com"))

    let openID4VCIRepository = OpenID4VCIRepositoryProtocolSpy()
    openID4VCIRepository.fetchMetadataFromReturnValue = metadataJwsMock

    let actorIdentityValidator = ActorIdentityValidatorProtocolSpy()

    self.openID4VCIRepository = openID4VCIRepository
    self.actorIdentityValidator = actorIdentityValidator

    Container.shared.openID4VCIRepository.register { openID4VCIRepository }
    Container.shared.actorIdentityValidator.register { actorIdentityValidator }
    useCase = FetchMetadataUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_fetchesAndValidatesMetadata() async throws {
    let metadataJws = try await useCase(for: issuerUrl)

    #expect(metadataJws == metadataJwsMock)
    #expect(openID4VCIRepository.fetchMetadataFromCallsCount == 1)
    #expect(openID4VCIRepository.fetchMetadataFromReceivedIssuerUrl == issuerUrl)
    #expect(actorIdentityValidator.validateCallsCount == 1)
    #expect(actorIdentityValidator.validateReceivedMetadataJws == metadataJwsMock)
  }

  @Test
  func callAsFunction_fetchMetadataFails_throwsWithoutValidating() async throws {
    openID4VCIRepository.fetchMetadataFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(for: issuerUrl)
    }
    #expect(!actorIdentityValidator.validateCalled)
  }

  @Test
  func callAsFunction_invalidActorIdentity_throws() async throws {
    actorIdentityValidator.validateThrowableError = GovernanceError.unverifiedActor

    await #expect(throws: GovernanceError.unverifiedActor) {
      _ = try await useCase(for: issuerUrl)
    }
  }

  // MARK: Private

  private let issuerUrl: URL
  private let metadataJwsMock = CredentialIssuerMetadataJWT.Mock.sample

  private let useCase: FetchMetadataUseCase
  private let openID4VCIRepository: OpenID4VCIRepositoryProtocolSpy
  private let actorIdentityValidator: ActorIdentityValidatorProtocolSpy
}
