import BITCore
import BITCredential
import BITL10n
import BITOpenID
import FactoryKit
import Foundation
import Observation

@MainActor
@Observable
final class TransactionCodeViewModel: Vibrating {

  // MARK: Lifecycle

  init(context: CredentialIssuanceContext, transactionCode: TransactionCode, onCompletion: @escaping (TransactionCodeResult) -> Void) {
    self.context = context
    self.transactionCode = transactionCode
    self.onCompletion = onCompletion
  }

  // MARK: Internal

  let transactionCode: TransactionCode
  private(set) var code = ""
  private(set) var errorMessage: String?
  private(set) var isSubmitting = false
  var isDismissTriggered = false

  var footer: String {
    guard let description = transactionCode.description, !description.isEmpty else {
      return L10n.receiveTransactionCodeNote
    }
    return description
  }

  var isSubmissionAllowed: Bool {
    guard !isSubmitting, errorMessage == nil, !code.isEmpty else { return false }
    guard let length = transactionCode.length, length > 0 else { return true }
    return code.count == length
  }

  func onCodeChange(_ value: String) {
    let sanitizedValue = sanitize(value)
    guard sanitizedValue != code else { return }

    code = sanitizedValue
    errorMessage = nil
  }

  func submit() async {
    guard isSubmissionAllowed else { return }

    isSubmitting = true
    defer { isSubmitting = false }

    do {
      let result = try await issueCredentialUseCase(context: context, transactionCode: code)
      finish(with: .issued(result))
    } catch {
      if case .invalidTransactionCode = invitationErrorMapper(error) as? InvitationError {
        errorMessage = L10n.receiveTransactionCodeErrorNote
        vibrate(.error)
      } else {
        finish(with: .failed(error))
      }
    }
  }

  func close() {
    finish(with: .cancelled)
  }

  func onDisappear() {
    guard !hasCompleted else { return }
    hasCompleted = true
    onCompletion(result ?? .cancelled)
  }

  // MARK: Private

  private let context: CredentialIssuanceContext

  @ObservationIgnored private let onCompletion: (TransactionCodeResult) -> Void
  @ObservationIgnored private var result: TransactionCodeResult?
  @ObservationIgnored private var hasCompleted = false

  @ObservationIgnored @Injected(\.issueCredentialUseCase) private var issueCredentialUseCase: IssueCredentialUseCaseProtocol
  @ObservationIgnored @Injected(\.invitationErrorMapper) private var invitationErrorMapper: InvitationErrorMapping

  private func finish(with result: TransactionCodeResult) {
    self.result = result
    isDismissTriggered = true
  }

  private func sanitize(_ value: String) -> String {
    let allowedValue = switch transactionCode.inputMode {
    case .numeric:
      value.compactMap(\.wholeNumberValue).filter { (0...9).contains($0) }.map(String.init).joined()
    case .text:
      value
    }

    guard let length = transactionCode.length, length > 0 else { return allowedValue }
    return String(allowedValue.prefix(length))
  }
}
