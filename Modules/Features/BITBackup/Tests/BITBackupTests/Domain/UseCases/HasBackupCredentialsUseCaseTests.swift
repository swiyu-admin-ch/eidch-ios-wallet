// swiftlint:disable implicitly_unwrapped_optional
import BITCredentialShared
import FactoryKit
import FactoryTesting
import Testing
@testable import BITBackup
@testable import BITCredential
@testable import BITTestingCore

@Suite(.container)
struct HasBackupCredentialsUseCaseTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    useCase = HasBackupCredentialsUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_emptyCredentials_returnsFalse() async throws {
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = []

    let hasCredentials = try await useCase()

    #expect(!hasCredentials)
    #expect(credentialRepository.getAllAcceptedVerifiableCredentialsCallsCount == 1)
  }

  @Test
  func callAsFunction_nonEmptyCredentials_returnsTrue() async throws {
    credentialRepository.getAllAcceptedVerifiableCredentialsReturnValue = [.Mock.sampleWithoutKeyBinding]

    let hasCredentials = try await useCase()

    #expect(hasCredentials)
    #expect(credentialRepository.getAllAcceptedVerifiableCredentialsCallsCount == 1)
  }

  @Test
  func callAsFunction_repositoryThrows_throws() async {
    credentialRepository.getAllAcceptedVerifiableCredentialsThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      try await useCase()
    }
  }

  // MARK: Private

  private var credentialRepository: CredentialRepositoryProtocolSpy!
  private var useCase: HasBackupCredentialsUseCaseProtocol!

  private mutating func registerMocks() {
    let credentialRepository = CredentialRepositoryProtocolSpy()
    self.credentialRepository = credentialRepository
    Container.shared.credentialRepository.register { credentialRepository }
  }
}
