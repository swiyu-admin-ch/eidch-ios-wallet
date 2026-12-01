import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared

@Suite(.container) @MainActor
struct DocumentSelectionViewModelTests {

  // MARK: Lifecycle

  init() {
    let context = EIDRequestContext()
    Container.shared.eidRequestContext.register { context }
    self.context = context
    viewModel = DocumentSelectionViewModel()
  }

  // MARK: Internal

  @Test
  func passportSkipsChipConfirmation() {
    viewModel.didSelect(.passport)

    #expect(viewModel.destination == .dataPrivacyView)
    #expect(context.identityType == .passport)
  }

  @Test
  func identityCardAsksForChipConfirmation() {
    viewModel.didSelect(.identityCard)

    #expect(viewModel.destination == .chipSymbolConfirmation(.identityCard))
    #expect(context.identityType == .identityCard)
  }

  @Test
  func nonEuEftaPermitAsksForChipConfirmation() {
    viewModel.didSelect(.nonEuEftaResidentPermit)

    #expect(viewModel.destination == .chipSymbolConfirmation(.nonEuEftaResidentPermit))
    #expect(context.identityType == .foreignerPermit)
  }

  @Test
  func euEftaPermitGoesToOnSiteProcess() {
    viewModel.didSelect(.euEftaResidentPermit)

    #expect(viewModel.destination == .onSiteProcess(.euEftaResidentPermit))
    #expect(context.identityType == .foreignerPermit)
  }

  @Test
  func legitimationCardGoesToOnSiteProcess() {
    viewModel.didSelect(.legitimationCard)

    #expect(viewModel.destination == .onSiteProcess(.legitimationCard))
    #expect(context.identityType == .foreignerPermit)
  }

  @Test
  func reselectingOverridesPreviousIdentityType() {
    viewModel.didSelect(.identityCard)
    viewModel.didSelect(.passport)

    #expect(viewModel.destination == .dataPrivacyView)
    #expect(context.identityType == .passport)
  }

  // MARK: Private

  private let context: EIDRequestContext
  private let viewModel: DocumentSelectionViewModel
}
