import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITPresentation

@MainActor
@Suite(.container)
struct CompatibleCredentialViewModelTests {

  // MARK: Internal

  @Test
  func verifierDisplay_oneLanguage_returnsDisplayInLanguage() throws {
    Container.shared.preferredUserLanguageCodes.register { ["en"] }

    let viewModel = CompatibleCredentialViewModel(context: contextMock)

    #expect(viewModel.verifierDisplay.name == "entityName en-US")
    #expect(try String(data: #require(viewModel.verifierDisplay.logo), encoding: .utf8) == "EN_logoUri")
    #expect(viewModel.verifierDisplay.isCheckApp == contextMock.isCheckApp)
  }

  @Test
  func didSelect_verifiedQuery_navigatesAndSelectsCredential() {
    let selectedCredential = CompatibleCredential.Mock.diploma
    let context = AuthorizationRequestContext(authorizationRequestJWS: .Mock.sample, compatibleCredentials: [.Mock.BIT, selectedCredential])
    #expect(context.selectedCredential == nil)
    let viewModel = CompatibleCredentialViewModel(context: context)

    viewModel.didSelect(credential: selectedCredential.credential)

    #expect(context.selectedCredential == selectedCredential)
    guard case .requestReview(let destinationContext) = viewModel.destination else {
      Issue.record("Expected request review destination")
      return
    }
    #expect(destinationContext == context)
  }

  @Test(arguments: [PresentationTransport.network, .proximity])
  func didSelect_unverifiedQuery_navigatesAndSelectsCredential(transport: PresentationTransport) {
    let selectedCredential = CompatibleCredential.Mock.diploma
    let context = AuthorizationRequestContext(
      authorizationRequestJWS: .Mock.identityTrustedWithoutVerifiedQuery,
      compatibleCredentials: [.Mock.BIT, selectedCredential],
      hasVerifiedQuery: false,
      transport: transport)
    #expect(context.selectedCredential == nil)
    let viewModel = CompatibleCredentialViewModel(context: context)

    viewModel.didSelect(credential: selectedCredential.credential)

    #expect(context.selectedCredential == selectedCredential)
    guard case .unregisteredRequest(let destinationContext) = viewModel.destination else {
      Issue.record("Expected request review destination")
      return
    }
    #expect(destinationContext == context)
  }

  // MARK: Private

  private let contextMock = AuthorizationRequestContext.Mock.vcSdJwtSample
}
