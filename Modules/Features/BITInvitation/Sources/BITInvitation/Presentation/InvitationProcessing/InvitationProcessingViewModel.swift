import BITCore
import BITCredential
import BITOpenID
import FactoryKit
import Foundation
import NavigatorUI

// MARK: - InvitationProcessingViewModel

@MainActor
@Observable
public class InvitationProcessingViewModel: ViewModel, Vibrating {

  // MARK: Lifecycle

  public init(url: URL, origin: InvitationOrigin) {
    self.url = url
    self.origin = origin
    super.init()
  }

  isolated deinit {
    cancelProcessing()
  }

  // MARK: Public

  public var destination: InvitationDestinations?
  public private(set) var error: Error?

  public func onAppear() async {
    guard processing.state == .idle else { return }

    await process {
      try await self.processInvitationUseCase(url: self.url)
    }
  }

  public func cancelProcessing() {
    processing.cancel()
  }

  // MARK: Internal

  var bluetoothPermissionStatus: BluetoothPermissionStatus?
  var isBackToScannerTriggered = false
  var isNavigationCloseTriggered = false
  var isDeferredCredentialSaved = false
  private(set) var errorCode: String?

  func close() {
    cancelProcessing()
    switch origin {
    case .scan:
      isBackToScannerTriggered = true
    case .deeplink:
      isNavigationCloseTriggered = true
    }
  }

  func onBluetoothPermissionChange(_ permission: BluetoothPermissionStatus) async {
    bluetoothPermissionStatus = permission
    guard bluetoothPermissionStatus == .authorized else { return }

    await process {
      try await self.processProximityEngagementUseCase(url: self.url)
    }
  }

  // MARK: Private

  private let url: URL
  private let origin: InvitationOrigin

  @ObservationIgnored private let processing = TaskRunner()

  @ObservationIgnored @Injected(\.invitationErrorMapper) private var invitationErrorMapper: InvitationErrorMapping
  @ObservationIgnored @Injected(\.processInvitationUseCase) private var processInvitationUseCase: ProcessInvitationUseCaseProtocol
  @ObservationIgnored @Injected(\.processProximityEngagementUseCase) private var processProximityEngagementUseCase: ProcessProximityEngagementUseCaseProtocol
  @ObservationIgnored @Injected(\.issueCredentialUseCase) private var issueCredentialUseCase: IssueCredentialUseCaseProtocol
  @ObservationIgnored @Injected(\.accessibilityFeedback) private var accessibilityFeedback: InvitationAccessibilityFeedbackProtocol
  @ObservationIgnored @Injected(\.announcementDelay) private var announcementDelay: Duration

  private func process(_ useCase: @escaping @MainActor () async throws -> InvitationProcessingResult) async {
    error = nil
    errorCode = nil
    await processing.run {
      async let _ = self.announceProcessingInProgressAfterDelay()
      do {
        let result = try await useCase()
        try Task.checkCancellation()
        await self.handleResult(result)
      } catch {
        guard !Task.isCancelled else { return }
        self.handleError(error)
      }
    }
  }

  private func announceProcessingInProgressAfterDelay() async {
    try? await Task.sleep(for: announcementDelay)
    guard !Task.isCancelled else { return }
    accessibilityFeedback.announceProcessingInProgress()
  }

  private func handleResult(_ result: InvitationProcessingResult) async {
    switch result {
    case .credentialOffer(let context):
      if let transactionCode = context.offer.transactionCode {
        requestTransactionCode(transactionCode, for: context)
      } else {
        await issueCredential(with: context)
      }
    case .presentation(let context):
      vibrate(.success)
      destination = .external(.presentation(context))
    case .bluetoothPermissionRequired:
      vibrate(.success)
      bluetoothPermissionStatus = .requestPermission
    }
  }

  private func requestTransactionCode(_ transactionCode: TransactionCode, for context: CredentialIssuanceContext) {
    let onCompletion = Callback<TransactionCodeResult> { [weak self] result in
      self?.handleTransactionCodeResult(result)
    }
    destination = .transactionCode(context, transactionCode, onCompletion)
  }

  private func handleTransactionCodeResult(_ result: TransactionCodeResult) {
    switch result {
    case .issued(let issuanceResult):
      handleIssuanceResult(issuanceResult)
    case .failed(let error):
      handleError(error)
    case .cancelled:
      close()
    }
  }

  private func issueCredential(with context: CredentialIssuanceContext) async {
    do {
      let result = try await issueCredentialUseCase(context: context, transactionCode: nil)
      try Task.checkCancellation()
      handleIssuanceResult(result)
    } catch {
      guard !Task.isCancelled else { return }
      handleError(error)
    }
  }

  private func handleIssuanceResult(_ result: IssuanceResult) {
    vibrate(.success)
    switch result {
    case .credential(let credential):
      destination = .offer(credential)
    case .deferred:
      isDeferredCredentialSaved = true
    }
  }

  private func handleError(_ error: Error) {
    errorCode = error as? ProcessInvitationUseCaseError == .wrongScheme ? nil : log(error).displayCode

    let mappedError = invitationErrorMapper(error) as? InvitationError ?? .invalidQRCode()
    self.error = mappedError
    vibrate(.error)

    guard let dataset = mappedError.errorDataset else { return }
    let onClose = Callback<Void> { [weak self] in
      Task { @MainActor [weak self] in self?.close() }
    }
    let response = (error as? FetchAuthorizationRequestUseCaseError)?.presentationResponse
    destination = .loadingError(dataset.appendingErrorCode(errorCode), onClose, response)
  }
}
