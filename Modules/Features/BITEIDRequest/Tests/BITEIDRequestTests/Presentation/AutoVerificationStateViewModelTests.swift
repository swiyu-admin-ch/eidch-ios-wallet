import BITL10n
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITTestingCore

@MainActor
struct AutoVerificationStateViewModelTests {

  // MARK: Internal

  @Test
  func init_filesNotSubmitted_success() throws {
    let viewModel = try AutoVerificationStateViewModel(requestCase: mockEidRequestCase, delegate: delegate)

    #expect(viewModel.id == mockEidRequestCase.id)
    #expect(viewModel.fullName == "\(mockEidRequestCase.firstName) \(mockEidRequestCase.lastName)")
    #expect(viewModel.filesSubmitted == false)
    #expect(viewModel.notificationTitle == L10n.tkEidRequestNotificationWalletPairingPrimary)
    #expect(viewModel.notificationContent == L10n.tkEidRequestNotificationWalletPairingSecondary)
    #expect(viewModel.primaryActionLabel == L10n.tkEidRequestNotificationWalletPairingButton)
    #expect(viewModel.delegate != nil)
  }

  @Test
  func init_filesSubmitted_success() throws {
    var requestCase = mockEidRequestCase
    requestCase.filesSubmitted = true

    let viewModel = try AutoVerificationStateViewModel(requestCase: requestCase, delegate: delegate)

    #expect(viewModel.id == requestCase.id)
    #expect(viewModel.fullName == "\(requestCase.firstName) \(requestCase.lastName)")
    #expect(viewModel.filesSubmitted == true)
    #expect(viewModel.notificationTitle == L10n.tkEidRequestNotificationAutoVerificationFilesSubmittedPrimary(viewModel.fullName))
    #expect(viewModel.notificationContent == L10n.tkEidRequestNotificationAutoVerificationFilesSubmittedSecondary)
    #expect(viewModel.primaryActionLabel == L10n.tkEidRequestNotificationWalletPairingButton)
    #expect(viewModel.delegate != nil)
  }

  @Test
  func primaryAction() throws {
    let viewModel = try AutoVerificationStateViewModel(requestCase: mockEidRequestCase, delegate: delegate)

    viewModel.primaryAction()

    #expect(delegate.didTapIdentityCheckCaseIdReceivedCaseId == mockEidRequestCase.id)
  }

  // MARK: Private

  private let mockEidRequestCase: EIDRequestCase = .Mock.sampleAutoVerification
  private let delegate = RequestCaseViewStateDelegateSpy()
}
