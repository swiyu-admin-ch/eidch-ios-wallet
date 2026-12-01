import FactoryKit
import FactoryTesting
import Testing
@testable import BITEIDRequest

@Suite(.container) @MainActor
struct LegalRepresentantViewModelTests {

  // MARK: Lifecycle

  init() {
    let context = EIDRequestContext()
    Container.shared.eidRequestContext.register { context }
    self.context = context
    viewModel = LegalRepresentantViewModel()
  }

  // MARK: Internal

  @Test(arguments: [true, false])
  func actionStoresAnswerAndContinuesToScan(hasLegalRepresentant: Bool) {
    viewModel.action(hasLegalRepresentant)

    #expect(viewModel.destination == .scanDocumentInformation(isBackEnabled: true))
    #expect(context.hasLegalRepresentant == hasLegalRepresentant)
  }

  // MARK: Private

  private let context: EIDRequestContext
  private let viewModel: LegalRepresentantViewModel
}
