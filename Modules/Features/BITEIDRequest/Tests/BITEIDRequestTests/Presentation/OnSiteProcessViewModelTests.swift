import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared

@Suite(.container) @MainActor
struct OnSiteProcessViewModelTests {

  // MARK: Lifecycle

  init() {
    let context = EIDRequestContext(identityType: .identityCard)
    Container.shared.eidRequestContext.register { context }
    self.context = context
  }

  // MARK: Internal

  @Test
  func swissIdentityCardOffersThePassportAlternative() {
    let viewModel = OnSiteProcessViewModel(documentSelection: .identityCard)

    #expect(viewModel.isPassportBypassEnabled)
  }

  @Test(arguments: [DocumentSelection.nonEuEftaResidentPermit, .euEftaResidentPermit, .legitimationCard])
  func residentPermitDoesNotOfferThePassportAlternative(documentSelection: DocumentSelection) {
    let viewModel = OnSiteProcessViewModel(documentSelection: documentSelection)

    #expect(!viewModel.isPassportBypassEnabled)
  }

  @Test
  func continueWithPassportSwitchesDocumentAndContinuesToDataPrivacy() {
    let viewModel = OnSiteProcessViewModel(documentSelection: .identityCard)

    viewModel.continueWithPassport()

    #expect(viewModel.destination == .dataPrivacyView)
    #expect(context.identityType == .passport)
  }

  // MARK: Private

  private let context: EIDRequestContext
}
