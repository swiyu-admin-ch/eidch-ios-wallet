import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITInvitation
@testable import BITOpenID
@testable import BITTestingCore

@Suite(.container) @MainActor
struct IssueCredentialUseCaseTests {

  // MARK: Lifecycle

  init() {
    Container.shared.reset()
    let fetchCredentialUseCase = FetchCredentialUseCaseProtocolSpy()
    let credentialRepository = CredentialRepositoryProtocolSpy()
    self.fetchCredentialUseCase = fetchCredentialUseCase
    self.credentialRepository = credentialRepository
    Container.shared.fetchCredentialUseCase.register { fetchCredentialUseCase }
    Container.shared.credentialRepository.register { credentialRepository }
    useCase = IssueCredentialUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_verifiableCredential_returnsCredential() async throws {
    let credential = VerifiableCredential.Mock.sample
    fetchCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = credential

    let result = try await useCase(context: context, transactionCode: nil)

    guard case .credential(let receivedCredential) = result else {
      Issue.record("Expected credential result")
      return
    }
    #expect(receivedCredential.id == credential.id)
    #expect(fetchCredentialUseCase.callAsFunctionContextTransactionCodeCallsCount == 1)
    #expect(fetchCredentialUseCase.callAsFunctionContextTransactionCodeReceivedArguments?.transactionCode == nil)
    #expect(!fetchCredentialUseCase.callAsFunctionFromCalled)
    #expect(!credentialRepository.createDeferredCredentialCalled)
  }

  @Test
  func callAsFunction_withTransactionCode_forwardsTransactionCode() async throws {
    fetchCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = VerifiableCredential.Mock.sample

    _ = try await useCase(context: context, transactionCode: "493536")

    #expect(fetchCredentialUseCase.callAsFunctionContextTransactionCodeReceivedArguments?.transactionCode == "493536")
  }

  @Test
  func callAsFunction_cancelledAfterIssuance_returnsCredential() async throws {
    let credential = VerifiableCredential.Mock.sample
    fetchCredentialUseCase.callAsFunctionContextTransactionCodeClosure = { _, _ in
      withUnsafeCurrentTask { $0?.cancel() }
      return credential
    }

    let result = try await Task { try await useCase(context: context, transactionCode: nil) }.value

    guard case .credential(let receivedCredential) = result else {
      Issue.record("Expected credential result")
      return
    }
    #expect(receivedCredential.id == credential.id)
  }

  @Test
  func callAsFunction_deferredCredential_savesAndReturnsDeferred() async throws {
    let deferredCredential = DeferredCredential.Mock.sample
    fetchCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = deferredCredential
    credentialRepository.createDeferredCredentialReturnValue = deferredCredential

    let result = try await useCase(context: context, transactionCode: nil)

    guard case .deferred = result else {
      Issue.record("Expected deferred result")
      return
    }
    #expect(credentialRepository.createDeferredCredentialCallsCount == 1)
    #expect(credentialRepository.createDeferredCredentialReceivedDeferredCredential == deferredCredential)
  }

  @Test
  func callAsFunction_fetchThrows_throws() async {
    fetchCredentialUseCase.callAsFunctionContextTransactionCodeThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(context: context, transactionCode: nil)
    }
  }

  @Test
  func callAsFunction_saveDeferredThrows_throws() async {
    fetchCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = DeferredCredential.Mock.sample
    credentialRepository.createDeferredCredentialThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(context: context, transactionCode: nil)
    }
  }

  // MARK: Private

  private let context = CredentialIssuanceContext.Mock.sample
  private let useCase: IssueCredentialUseCase
  private let fetchCredentialUseCase: FetchCredentialUseCaseProtocolSpy
  private let credentialRepository: CredentialRepositoryProtocolSpy
}
