import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared

@Suite(.container) @MainActor
struct ChipSymbolConfirmationViewModelTests {

  // MARK: Lifecycle

  init() {
    let context = EIDRequestContext()
    Container.shared.eidRequestContext.register { context }
    self.context = context
  }

  // MARK: Internal

  @Test
  func confirmContinuesToDataPrivacy() {
    let viewModel = ChipSymbolConfirmationViewModel(documentSelection: .identityCard)

    viewModel.confirm()

    #expect(viewModel.destination == .dataPrivacyView)
    #expect(context.identityType == .identityCard)
  }

  @Test
  func confirmRestoresIdentityTypeAfterPassportBypass() {
    context.identityType = .passport
    let viewModel = ChipSymbolConfirmationViewModel(documentSelection: .identityCard)

    viewModel.confirm()

    #expect(context.identityType == .identityCard)
  }

  @Test
  func identityCardDenyGoesToSwissPassportDocumentSection() {
    context.identityType = .identityCard
    let viewModel = ChipSymbolConfirmationViewModel(documentSelection: .identityCard)

    viewModel.deny()

    #expect(viewModel.destination == .swissPassportDocumentSection(.identityCard))
    #expect(context.identityType == .identityCard)
  }

  @Test
  func nonEuEftaPermitDenyOpensTheOnSiteIntroduction() {
    context.identityType = .foreignerPermit
    let viewModel = ChipSymbolConfirmationViewModel(documentSelection: .nonEuEftaResidentPermit)

    viewModel.deny()

    #expect(viewModel.destination == .onSiteProcessIntroduction(.nonEuEftaResidentPermit))
    #expect(context.identityType == .foreignerPermit)
  }

  @Test
  func imageMatchesTheSelectedDocument() {
    #expect(ChipSymbolConfirmationViewModel(documentSelection: .identityCard).image.name == Assets.idcardChip.name)
    #expect(ChipSymbolConfirmationViewModel(documentSelection: .nonEuEftaResidentPermit).image.name == Assets.foreignerCardChip.name)
  }

  // MARK: Private

  private let context: EIDRequestContext
}
