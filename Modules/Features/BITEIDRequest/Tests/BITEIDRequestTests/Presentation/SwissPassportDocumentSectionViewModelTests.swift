import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared

@Suite(.container) @MainActor
struct SwissPassportDocumentSectionViewModelTests {

  // MARK: Lifecycle

  init() {
    let context = EIDRequestContext(identityType: .identityCard)
    Container.shared.eidRequestContext.register { context }
    self.context = context
  }

  // MARK: Internal

  @Test
  func usePassportSwitchesDocumentAndContinuesToDataPrivacy() {
    let viewModel = SwissPassportDocumentSectionViewModel(documentSelection: .identityCard)

    viewModel.usePassport()

    #expect(viewModel.destination == .dataPrivacyView)
    #expect(context.identityType == .passport)
  }

  @Test
  func orderOnSiteContinuesToTheOnSiteProcess() {
    let viewModel = SwissPassportDocumentSectionViewModel(documentSelection: .identityCard)

    viewModel.orderOnSite()

    #expect(viewModel.destination == .onSiteProcess(.identityCard))
    #expect(context.identityType == .identityCard)
  }

  // MARK: Private

  private let context: EIDRequestContext
}
