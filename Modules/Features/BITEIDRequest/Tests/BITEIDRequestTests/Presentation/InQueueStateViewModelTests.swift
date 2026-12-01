import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared
@testable import BITTestingCore

@MainActor
struct InQueueStateViewModelTests {

  // MARK: Internal

  @Test
  func init_validRequestCase_success() throws {
    let viewModel = try InQueueStateViewModel(requestCase: mockEidRequestCase, delegate: delegate)

    #expect(viewModel.fullName == "\(mockEidRequestCase.firstName) \(mockEidRequestCase.lastName)")
    #expect(viewModel.onlineSessionStartOpenAt == mockEidRequestCase.state?.onlineSessionStartOpenAt)
    #expect(viewModel.formattedDate == mockEidRequestCase.state?.onlineSessionStartOpenAt?.longDateFormat)
    #expect(viewModel.id == mockEidRequestCase.id)
    #expect(viewModel.delegate != nil)
  }

  @Test
  func init_invalidRequestCase_throwsInvalidState() {
    #expect(throws: RequestCaseViewStateError.invalidState) {
      try InQueueStateViewModel(requestCase: .Mock.sampleAVReady)
    }
  }

  @Test
  func primaryAction_success() throws {
    let viewModel = try InQueueStateViewModel(requestCase: mockEidRequestCase, delegate: delegate)

    viewModel.primaryAction()

    #expect(delegate.didTapObtainConsentCaseIdReceivedCaseId == mockEidRequestCase.id)
  }

  // MARK: Private

  private let mockEidRequestCase: EIDRequestCase = .Mock.sampleInQueue
  private let delegate = RequestCaseViewStateDelegateSpy()
}
