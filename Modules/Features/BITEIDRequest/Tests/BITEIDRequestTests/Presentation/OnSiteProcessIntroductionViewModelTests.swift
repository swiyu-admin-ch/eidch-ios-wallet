import Testing
@testable import BITEIDRequest

@Suite @MainActor
struct OnSiteProcessIntroductionViewModelTests {

  @Test
  func orderOnSiteContinuesToTheOnSiteProcess() {
    let viewModel = OnSiteProcessIntroductionViewModel(documentSelection: .euEftaResidentPermit)

    viewModel.orderOnSite()

    #expect(viewModel.destination == .onSiteProcess(.euEftaResidentPermit))
  }
}
