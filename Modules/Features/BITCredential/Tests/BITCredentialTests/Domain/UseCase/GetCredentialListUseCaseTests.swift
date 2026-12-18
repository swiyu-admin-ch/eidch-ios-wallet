import FactoryKit
import FactoryTesting
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITTestingCore

@Suite(.container)
struct GetCredentialListUseCaseTests {

  // MARK: Lifecycle

  init() {
    let credentialRepository = CredentialRepositoryProtocolSpy()
    let credentialRenderer = CredentialRendererProtocolSpy()
    credentialRepository.getAllReturnValue = Self.storedCredentials
    credentialRenderer.renderVerifiableCredentialClosure = { credential in
      var rendered = credential
      rendered.displays = [Self.display]
      return rendered
    }
    credentialRenderer.renderDeferredCredentialClosure = { credential in
      var rendered = credential
      rendered.displays = [Self.display]
      return rendered
    }

    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.credentialRenderer.register { credentialRenderer }

    self.credentialRepository = credentialRepository
    self.credentialRenderer = credentialRenderer
  }

  // MARK: Internal

  @Test
  func callAsFunction_rendersTheCardOfEveryStoredCredentialInOrder() async throws {
    let credentials = try await GetCredentialListUseCase()()

    #expect(credentials.map(\.id) == Self.storedCredentials.map(\.id))
    #expect(credentials.allSatisfy { $0.displays == [Self.display] })
    #expect(credentialRenderer.renderVerifiableCredentialCallsCount == 2)
    #expect(credentialRenderer.renderDeferredCredentialCallsCount == 1)
    #expect(!credentialRenderer.renderWithClaimsCalled)
  }

  @Test
  func callAsFunction_slowFirstRendering_keepsTheStoredOrder() async throws {
    let slowId = Self.storedCredentials[0].id
    credentialRenderer.renderVerifiableCredentialClosure = { credential in
      if credential.id == slowId {
        try? await Task.sleep(for: .milliseconds(50))
      }
      return credential
    }

    let credentials = try await GetCredentialListUseCase()()

    #expect(credentials.map(\.id) == Self.storedCredentials.map(\.id))
  }

  @Test
  func callAsFunction_repositoryFails_throws() async {
    credentialRepository.getAllThrowableError = TestingError.error

    await #expect(throws: TestingError.self) {
      _ = try await GetCredentialListUseCase()()
    }
    #expect(!credentialRenderer.renderVerifiableCredentialCalled)
  }

  // MARK: Private

  private static let display = CredentialDisplay(name: "card", locale: "de-CH")
  private static let storedCredentials: [any CredentialProtocol] = [
    VerifiableCredential.Mock.sample,
    DeferredCredential.Mock.sample,
    VerifiableCredential.Mock.diploma,
  ]

  private let credentialRepository: CredentialRepositoryProtocolSpy
  private let credentialRenderer: CredentialRendererProtocolSpy

}
