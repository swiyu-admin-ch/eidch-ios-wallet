import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITAnyCredentialFormat
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container)
struct RefreshCredentialsUseCaseTests {

  // MARK: Lifecycle

  init() {
    let credentialRepository = CredentialRepositoryProtocolSpy()
    credentialRepository.getAllDeferredCredentialsReturnValue = Self.deferredCredentials
    credentialRepository.getAllVerifiableCredentialsClosure = { [credentialRepository] in
      credentialRepository.getAllVerifiableCredentialsCallsCount == 1 ? Self.verifiableCredentials : Self.refreshedVerifiableCredentials
    }
    let refreshDeferredCredentialUseCase = RefreshDeferredCredentialUseCaseProtocolSpy()
    let refreshVerifiableCredentialsUseCase = RefreshVerifiableCredentialsUseCaseProtocolSpy()
    let checkAndUpdateCredentialStatusUseCase = CheckAndUpdateCredentialStatusUseCaseProtocolSpy()
    checkAndUpdateCredentialStatusUseCase.callAsFunctionReturnValue = Self.verifiableCredentials
    let getCredentialListUseCase = GetCredentialListUseCaseProtocolSpy()
    getCredentialListUseCase.callAsFunctionReturnValue = Self.deferredCredentials + Self.verifiableCredentials

    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.refreshDeferredCredentialUseCase.register { refreshDeferredCredentialUseCase }
    Container.shared.refreshVerifiableCredentialsUseCase.register { refreshVerifiableCredentialsUseCase }
    Container.shared.checkAndUpdateCredentialStatusUseCase.register { checkAndUpdateCredentialStatusUseCase }
    Container.shared.getCredentialListUseCase.register { getCredentialListUseCase }

    self.credentialRepository = credentialRepository
    self.refreshDeferredCredentialUseCase = refreshDeferredCredentialUseCase
    self.refreshVerifiableCredentialsUseCase = refreshVerifiableCredentialsUseCase
    self.checkAndUpdateCredentialStatusUseCase = checkAndUpdateCredentialStatusUseCase
    self.getCredentialListUseCase = getCredentialListUseCase
    useCase = RefreshCredentialsUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_refreshesEachKindOnceAndReturnsTheList() async throws {
    let result = try await useCase()

    #expect(result.count == Self.verifiableCredentials.count + Self.deferredCredentials.count)
    #expect(credentialRepository.getAllDeferredCredentialsCallsCount == 1)
    #expect(credentialRepository.getAllVerifiableCredentialsCallsCount == 2)
    #expect(getCredentialListUseCase.callAsFunctionCallsCount == 1)
    #expect(refreshDeferredCredentialUseCase.executeCallsCount == 1)
    #expect(refreshVerifiableCredentialsUseCase.callAsFunctionCallsCount == 1)
    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionCallsCount == 1)
  }

  @Test
  func callAsFunction_success_checksTheStatusOfTheRefreshedCredentials() async throws {
    _ = try await useCase()

    #expect(refreshDeferredCredentialUseCase.executeReceivedCredentials == Self.deferredCredentials)
    #expect(refreshVerifiableCredentialsUseCase.callAsFunctionReceivedCredentials == Self.verifiableCredentials)
    #expect(checkAndUpdateCredentialStatusUseCase.callAsFunctionReceivedCredentials == Self.refreshedVerifiableCredentials)
  }

  @Test
  func callAsFunction_getAllDeferredCredentialsFails_throwsError() async {
    credentialRepository.getAllDeferredCredentialsThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase()
    }
  }

  @Test
  func callAsFunction_refreshDeferredFails_throwsError() async {
    refreshDeferredCredentialUseCase.executeThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase()
    }
  }

  @Test
  func callAsFunction_getAllVerifiableCredentialsFails_throwsError() async {
    credentialRepository.getAllVerifiableCredentialsThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase()
    }
  }

  @Test
  func callAsFunction_checkAndUpdateStatusFails_throwsError() async {
    checkAndUpdateCredentialStatusUseCase.callAsFunctionThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase()
    }
  }

  @Test
  func callAsFunction_getCredentialListFails_throwsError() async {
    getCredentialListUseCase.callAsFunctionThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase()
    }
  }

  // MARK: Private

  private static let deferredCredentials = [DeferredCredential.Mock.sample, DeferredCredential.Mock.sampleWithoutMetadata]
  private static let verifiableCredentials = [VerifiableCredential.Mock.sample, VerifiableCredential.Mock.diploma]
  private static let refreshedVerifiableCredentials = [VerifiableCredential.Mock.sampleDisplaysAdditional]

  private let useCase: RefreshCredentialsUseCase
  private let credentialRepository: CredentialRepositoryProtocolSpy
  private let refreshDeferredCredentialUseCase: RefreshDeferredCredentialUseCaseProtocolSpy
  private let refreshVerifiableCredentialsUseCase: RefreshVerifiableCredentialsUseCaseProtocolSpy
  private let checkAndUpdateCredentialStatusUseCase: CheckAndUpdateCredentialStatusUseCaseProtocolSpy
  private let getCredentialListUseCase: GetCredentialListUseCaseProtocolSpy
}
