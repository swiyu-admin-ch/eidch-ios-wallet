import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCore
@testable import BITNonCompliance
@testable import BITPresentation

@MainActor
@Suite(.container)
struct PresentationResultViewModelTests {

  // MARK: Lifecycle

  init() {
    Container.shared.preferredUserLanguageCodes.register { ["en"] }
    Container.shared.isNonComplianceReportEnabled.register { true }
    Container.shared.currentDate.register { Self.dateMock }
    viewModel = PresentationResultViewModel(state: .deny(nil), context: verifiedQueryContext)
  }

  // MARK: Internal

  @Test
  func verifierDisplay_oneLanguage_returnsDisplayInLanguage() throws {
    #expect(viewModel.verifierDisplay.name == "entityName en-US")
    #expect(try String(data: #require(viewModel.verifierDisplay.logo), encoding: .utf8) == "EN_logoUri")
  }

  @Test
  func retry_triggersNavigationBack() {
    #expect(viewModel.isNavigationBackTriggered == false)

    viewModel.retry()

    #expect(viewModel.isNavigationBackTriggered == true)
  }

  @Test
  func isReportAllowed_deniedPresentation_returnsTrue() {
    #expect(viewModel.isReportAllowed == true)
  }

  @Test
  func isReportAllowed_transmittedPresentation_returnsFalse() {
    let viewModel = PresentationResultViewModel(state: .dataTransmitted(nil), context: verifiedQueryContext)

    #expect(viewModel.isReportAllowed == false)
  }

  @Test
  func isReportAllowed_failedPresentation_returnsFalse() {
    let viewModel = PresentationResultViewModel(state: .error(AppErrorEvent.Mock.testError), context: verifiedQueryContext)

    #expect(viewModel.isReportAllowed == false)
  }

  @Test
  func isReportAllowed_reportingDisabled_returnsFalse() {
    Container.shared.isNonComplianceReportEnabled.register { false }

    let viewModel = PresentationResultViewModel(state: .deny(nil), context: verifiedQueryContext)

    #expect(viewModel.isReportAllowed == false)
  }

  @Test
  func isReportAllowed_checkAppVerifier_returnsFalse() {
    let viewModel = PresentationResultViewModel(state: .deny(nil), context: .Mock.vcSdJwtSampleProximity)

    #expect(viewModel.isReportAllowed == false)
  }

  @Test
  func reportVerifier_verifiedQuery_opensTheReportTypes() {
    viewModel.reportVerifier()

    guard case .external(.declinedPresentationReport(let evidence, let actor)) = viewModel.destination else {
      Issue.record("Expected declined presentation report destination")
      return
    }
    #expect(evidence.authorizationRequestJwt == verifiedQueryContext.authorizationRequestJWS.rawJWS)
    #expect(evidence.createdAt == Self.dateMock)
    #expect(evidence.presentedCredentialIssuerDid == verifiedQueryContext.selectedCredential?.credential.issuer)
    #expect(actor?.name == viewModel.verifierDisplay.name)
    #expect(actor?.image == viewModel.verifierDisplay.logo)
  }

  @Test
  func reportVerifier_withoutVerifiedQuery_opensTheUnregisteredPresentationReport() {
    let context = AuthorizationRequestContext.Mock.vcSdJwtWithoutVerifiedQuery
    let viewModel = PresentationResultViewModel(state: .deny(nil), context: context)

    viewModel.reportVerifier()

    guard case .external(.unregisteredPresentationReport(let evidence, _)) = viewModel.destination else {
      Issue.record("Expected unregistered presentation report destination")
      return
    }
    #expect(evidence.authorizationRequestJwt == context.authorizationRequestJWS.rawJWS)
  }

  // MARK: Private

  private static let dateMock = Date(timeIntervalSince1970: 1_700_000_000)

  private let verifiedQueryContext = AuthorizationRequestContext.Mock.vcSdJwtSample
  private let viewModel: PresentationResultViewModel

}
