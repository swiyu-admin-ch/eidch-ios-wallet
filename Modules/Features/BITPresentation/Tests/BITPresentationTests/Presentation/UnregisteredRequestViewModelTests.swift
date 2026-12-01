import Testing
@testable import BITOpenID
@testable import BITPresentation

// MARK: - UnregisteredRequestViewModelTests

@MainActor
struct UnregisteredRequestViewModelTests {

  @Test
  func proceed_navigatesToRequestReview() {
    let context = AuthorizationRequestContext.Mock.vcSdJwtSample
    let viewModel = UnregisteredRequestViewModel(context: context)

    viewModel.proceed()

    guard case .requestReview(let destinationContext) = viewModel.destination else {
      Issue.record("Expected request review destination")
      return
    }
    #expect(destinationContext == context)
  }
}
