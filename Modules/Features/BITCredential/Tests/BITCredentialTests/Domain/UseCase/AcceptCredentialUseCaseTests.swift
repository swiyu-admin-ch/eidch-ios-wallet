import Combine
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITTestingCore

@Suite(.container)
struct AcceptCredentialUseCaseTests {

  // MARK: Lifecycle

  init() {
    let credentialRepository = CredentialRepositoryProtocolSpy()
    credentialRepository.acceptCredentialIdRecordsHistoryComplianceStatementReturnValue = Self.acceptedCredential
    let getActivityHistoryEnabledSubject = GetActivityHistoryEnabledSubjectUseCaseProtocolSpy()
    getActivityHistoryEnabledSubject.callAsFunctionReturnValue = CurrentValueSubject(true)
    Container.shared.credentialRepository.register { credentialRepository }
    Container.shared.getActivityHistoryEnabledSubjectUseCase.register { getActivityHistoryEnabledSubject }

    self.credentialRepository = credentialRepository
    self.getActivityHistoryEnabledSubject = getActivityHistoryEnabledSubject
    useCase = AcceptCredentialUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_success_returnsTheAcceptedCredential() async throws {
    let result = try await useCase(Self.credential, complianceStatement: Self.statement)

    #expect(result == Self.acceptedCredential)
  }

  @Test
  func callAsFunction_historyEnabled_acceptsAndRecordsTheIssuanceWithTheStatement() async throws {
    _ = try await useCase(Self.credential, complianceStatement: Self.statement)

    let arguments = try #require(credentialRepository.acceptCredentialIdRecordsHistoryComplianceStatementReceivedArguments)
    #expect(credentialRepository.acceptCredentialIdRecordsHistoryComplianceStatementCallsCount == 1)
    #expect(arguments.credentialId == Self.credential.id)
    #expect(arguments.recordsHistory)
    #expect(arguments.complianceStatement == Self.statement)
  }

  @Test
  func callAsFunction_historyDisabled_acceptsWithoutRecordingTheIssuance() async throws {
    getActivityHistoryEnabledSubject.callAsFunctionReturnValue = CurrentValueSubject(false)

    _ = try await useCase(Self.credential, complianceStatement: nil)

    let arguments = try #require(credentialRepository.acceptCredentialIdRecordsHistoryComplianceStatementReceivedArguments)
    #expect(!arguments.recordsHistory)
    #expect(arguments.complianceStatement == nil)
  }

  @Test
  func callAsFunction_acceptFails_throwsError() async {
    credentialRepository.acceptCredentialIdRecordsHistoryComplianceStatementThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await useCase(Self.credential, complianceStatement: Self.statement)
    }
  }

  // MARK: Private

  private static let credential = VerifiableCredential.Mock.sample
  private static let acceptedCredential = VerifiableCredential.Mock.diploma
  private static let statement = Data("statement".utf8)

  private let useCase: AcceptCredentialUseCase
  private let credentialRepository: CredentialRepositoryProtocolSpy
  private let getActivityHistoryEnabledSubject: GetActivityHistoryEnabledSubjectUseCaseProtocolSpy
}
