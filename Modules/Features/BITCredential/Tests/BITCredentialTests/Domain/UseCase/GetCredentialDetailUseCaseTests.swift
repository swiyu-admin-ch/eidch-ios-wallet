import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITTestingCore

@Suite(.container)
struct GetCredentialDetailUseCaseTests {

  // MARK: Lifecycle

  init() {
    let credentialRepository = CredentialRepositoryProtocolSpy()
    credentialRepository.getIdReturnValue = Self.credential
    let credentialRenderer = CredentialRendererProtocolSpy()
    credentialRenderer.renderWithClaimsClosure = { Self.withClaims(Self.card($0)) }
    credentialRenderer.renderVerifiableCredentialClosure = { Self.card($0) }
    credentialRenderer.renderDeferredCredentialClosure = { credential in
      var rendered = credential
      rendered.displays = Self.displays
      return rendered
    }
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.credentialRenderer.register { credentialRenderer }

    self.credentialRepository = credentialRepository
    self.credentialRenderer = credentialRenderer
    useCase = GetCredentialDetailUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_verifiableCredential_rendersTheStoredCredentialWithClaims() async throws {
    let credential = try #require(try await useCase(id: Self.credential.id) as? VerifiableCredential)

    #expect(credential == Self.withClaims(Self.card(Self.credential)))
    #expect(credentialRepository.getIdReceivedId == Self.credential.id)
    #expect(credentialRenderer.renderWithClaimsCallsCount == 1)
    #expect(credentialRenderer.renderWithClaimsReceivedCredential == Self.credential)
    #expect(!credentialRenderer.renderVerifiableCredentialCalled)
  }

  @Test
  func callAsFunction_claimsRenderingFails_returnsTheCardWithoutClaims() async throws {
    credentialRenderer.renderWithClaimsThrowableError = TestingError.error

    let credential = try #require(try await useCase(id: Self.credential.id) as? VerifiableCredential)

    #expect(credential.displays == Self.displays)
    #expect(credential.clusters.isEmpty)
    #expect(credentialRenderer.renderVerifiableCredentialCallsCount == 1)
  }

  @Test
  func callAsFunction_deferredCredential_rendersTheCardOnly() async throws {
    credentialRepository.getIdReturnValue = DeferredCredential.Mock.sample

    let credential = try #require(try await useCase(id: DeferredCredential.Mock.sample.id) as? DeferredCredential)

    #expect(credential.displays == Self.displays)
    #expect(credentialRenderer.renderDeferredCredentialCallsCount == 1)
    #expect(!credentialRenderer.renderWithClaimsCalled)
  }

  @Test
  func callAsFunction_repositoryThrows_throws() async {
    credentialRepository.getIdThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(id: Self.credential.id)
    }
    #expect(!credentialRenderer.renderWithClaimsCalled)
  }

  // MARK: Private

  private static let credential = VerifiableCredential.Mock.sample
  private static let displays = [CredentialDisplay(name: "card", locale: "de-CH", summary: "card summary")]
  private static let issuerDisplays = [CredentialIssuerDisplay(locale: "de-CH", name: "issuer", image: nil)]
  private static let clusters = [CredentialClaimCluster(claims: [CredentialClaim(path: [.string("claim")], value: "value")])]

  private let credentialRepository: CredentialRepositoryProtocolSpy
  private let credentialRenderer: CredentialRendererProtocolSpy
  private let useCase: GetCredentialDetailUseCase

  private static func card(_ credential: VerifiableCredential) -> VerifiableCredential {
    var rendered = credential
    rendered.displays = displays
    rendered.issuerDisplays = issuerDisplays
    rendered.clusters = []
    return rendered
  }

  private static func withClaims(_ credential: VerifiableCredential) -> VerifiableCredential {
    var rendered = credential
    rendered.clusters = clusters
    return rendered
  }
}
