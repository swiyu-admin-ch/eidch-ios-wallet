import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITInvitation
@testable import BITL10n
@testable import BITOpenID
@testable import BITTestingCore

// MARK: - TransactionCodeViewModelTests

@MainActor
@Suite(.container)
struct TransactionCodeViewModelTests {

  // MARK: Lifecycle

  init() {
    let issueCredentialUseCase = IssueCredentialUseCaseProtocolSpy()
    self.issueCredentialUseCase = issueCredentialUseCase
    Container.shared.issueCredentialUseCase.register { issueCredentialUseCase }
  }

  // MARK: Internal

  @Test
  func withInitialData() {
    let transactionCode = TransactionCode(length: 6, inputMode: .numeric, description: "Code from the e-mail")
    let viewModel = makeViewModel(transactionCode: transactionCode)

    #expect(viewModel.transactionCode == transactionCode)
    #expect(viewModel.code.isEmpty)
    #expect(viewModel.errorMessage == nil)
    #expect(!viewModel.isSubmitting)
    #expect(!viewModel.isSubmissionAllowed)
    #expect(!viewModel.isDismissTriggered)
  }

  @Test
  func footer_withDescription_showsDescription() {
    let viewModel = makeViewModel(transactionCode: TransactionCode(description: "Code from the e-mail"))

    #expect(viewModel.footer == "Code from the e-mail")
  }

  @Test(arguments: [nil, ""])
  func footer_withoutDescription_showsDefaultNote(description: String?) {
    let viewModel = makeViewModel(transactionCode: TransactionCode(description: description))

    #expect(viewModel.footer == L10n.receiveTransactionCodeNote)
  }

  @Test
  func onCodeChange_numeric_keepsDigitsUpToLength() {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: 6, inputMode: .numeric))

    viewModel.onCodeChange("12a3 4567٨9")

    #expect(viewModel.code == "123456")
    #expect(viewModel.isSubmissionAllowed)
  }

  @Test
  func onCodeChange_numericWithoutLength_keepsAllDigits() {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: nil, inputMode: .numeric))

    viewModel.onCodeChange("1-2-3")

    #expect(viewModel.code == "123")
    #expect(viewModel.isSubmissionAllowed)
  }

  @Test
  func onCodeChange_text_keepsAnyCharacterUpToLength() {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: 4, inputMode: .text))

    viewModel.onCodeChange("aB-3xyz")

    #expect(viewModel.code == "aB-3")
    #expect(viewModel.isSubmissionAllowed)
  }

  @Test
  func isSubmissionAllowed_shorterThanLength_isFalse() {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: 6, inputMode: .numeric))

    viewModel.onCodeChange("12345")

    #expect(!viewModel.isSubmissionAllowed)
  }

  @Test
  func submit_notAllowed_doesNotIssue() async {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: 6, inputMode: .numeric))
    viewModel.onCodeChange("123")

    await viewModel.submit()

    #expect(!issueCredentialUseCase.callAsFunctionContextTransactionCodeCalled)
    #expect(!viewModel.isDismissTriggered)
  }

  @Test
  func submit_whileSubmitting_disallowsSubmission() async {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: nil, inputMode: .numeric))
    var isSubmissionAllowedWhileSubmitting: Bool?
    issueCredentialUseCase.callAsFunctionContextTransactionCodeClosure = { [viewModel] _, _ in
      isSubmissionAllowedWhileSubmitting = viewModel.isSubmissionAllowed
      return .deferred
    }
    viewModel.onCodeChange("1")

    await viewModel.submit()

    #expect(isSubmissionAllowedWhileSubmitting == false)
    #expect(!viewModel.isSubmitting)
  }

  @Test
  func submit_issued_sendsCodeAndCompletesOnDisappear() async {
    let credential = VerifiableCredential.Mock.sample
    let transactionCode = TransactionCode(length: 6, inputMode: .numeric)
    let context = CredentialIssuanceContext.Mock.sample(requiredTransactionCode: transactionCode)
    let viewModel = makeViewModel(context: context, transactionCode: transactionCode)
    issueCredentialUseCase.callAsFunctionContextTransactionCodeReturnValue = .credential(credential)
    viewModel.onCodeChange("493536")

    await viewModel.submit()

    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeCallsCount == 1)
    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeReceivedArguments?.context.offer == context.offer)
    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeReceivedArguments?.transactionCode == "493536")
    #expect(viewModel.isDismissTriggered)
    #expect(completion.results.isEmpty)

    viewModel.onDisappear()

    guard case .issued(.credential(let receivedCredential)) = completion.results.first else {
      Issue.record("Expected issued credential result")
      return
    }
    #expect(completion.results.count == 1)
    #expect(receivedCredential.id == credential.id)
  }

  @Test
  func submit_invalidTransactionCode_showsErrorAndStaysOpen() async {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: 6, inputMode: .numeric))
    issueCredentialUseCase.callAsFunctionContextTransactionCodeThrowableError = OpenID4VCIRepositoryError.invalidTransactionCode("invalid_tx_code")
    viewModel.onCodeChange("000000")

    await viewModel.submit()

    #expect(viewModel.errorMessage == L10n.receiveTransactionCodeErrorNote)
    #expect(viewModel.code == "000000")
    #expect(!viewModel.isSubmissionAllowed)
    #expect(!viewModel.isSubmitting)
    #expect(!viewModel.isDismissTriggered)
    #expect(completion.results.isEmpty)
  }

  @Test
  func onCodeChange_afterInvalidTransactionCode_clearsErrorAndAllowsRetry() async {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: 6, inputMode: .numeric))
    issueCredentialUseCase.callAsFunctionContextTransactionCodeThrowableError = OpenID4VCIRepositoryError.invalidTransactionCode("invalid_tx_code")
    viewModel.onCodeChange("000000")
    await viewModel.submit()

    viewModel.onCodeChange("00000")
    viewModel.onCodeChange("000001")

    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.isSubmissionAllowed)
  }

  @Test
  func submit_repeatedInvalidTransactionCodes_keepsAcceptingRetriesWithoutLocalLimit() async {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: nil, inputMode: .numeric))
    issueCredentialUseCase.callAsFunctionContextTransactionCodeThrowableError = OpenID4VCIRepositoryError.invalidTransactionCode("invalid_tx_code")

    for attempt in 1...10 {
      viewModel.onCodeChange(String(attempt))
      await viewModel.submit()
    }

    #expect(issueCredentialUseCase.callAsFunctionContextTransactionCodeCallsCount == 10)
    #expect(viewModel.errorMessage != nil)
    #expect(!viewModel.isDismissTriggered)
  }

  @Test
  func submit_invalidGrant_completesWithFailure() async {
    let viewModel = makeViewModel(transactionCode: TransactionCode(length: nil, inputMode: .numeric))
    issueCredentialUseCase.callAsFunctionContextTransactionCodeThrowableError = FetchAnyVerifiableCredentialError.expiredInvitation
    viewModel.onCodeChange("1")

    await viewModel.submit()
    viewModel.onDisappear()

    #expect(viewModel.isDismissTriggered)
    #expect(viewModel.errorMessage == nil)
    guard case .failed(let error) = completion.results.first else {
      Issue.record("Expected failed result")
      return
    }
    #expect(error as? FetchAnyVerifiableCredentialError == .expiredInvitation)
  }

  @Test
  func close_completesWithCancelled() {
    let viewModel = makeViewModel(transactionCode: TransactionCode())

    viewModel.close()
    viewModel.onDisappear()

    #expect(viewModel.isDismissTriggered)
    guard case .cancelled = completion.results.first else {
      Issue.record("Expected cancelled result")
      return
    }
  }

  @Test
  func onDisappear_withoutResult_completesWithCancelled() {
    let viewModel = makeViewModel(transactionCode: TransactionCode())

    viewModel.onDisappear()

    guard case .cancelled = completion.results.first else {
      Issue.record("Expected cancelled result")
      return
    }
  }

  @Test
  func onDisappear_calledTwice_completesOnce() {
    let viewModel = makeViewModel(transactionCode: TransactionCode())

    viewModel.onDisappear()
    viewModel.onDisappear()

    #expect(completion.results.count == 1)
  }

  // MARK: Private

  private final class CompletionSpy {
    var results = [TransactionCodeResult]()
  }

  private let issueCredentialUseCase: IssueCredentialUseCaseProtocolSpy
  private let completion = CompletionSpy()

  private func makeViewModel(transactionCode: TransactionCode) -> TransactionCodeViewModel {
    makeViewModel(context: .Mock.sample(requiredTransactionCode: transactionCode), transactionCode: transactionCode)
  }

  private func makeViewModel(context: CredentialIssuanceContext, transactionCode: TransactionCode) -> TransactionCodeViewModel {
    TransactionCodeViewModel(context: context, transactionCode: transactionCode) { [completion] result in
      completion.results.append(result)
    }
  }
}
