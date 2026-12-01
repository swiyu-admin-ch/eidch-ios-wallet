import BITActivity
import BITCore
import BITL10n
import BITNavigation
import BITNonCompliance
import FactoryKit
import Foundation
import UIKit

// MARK: - PresentationResultViewModel

@MainActor
@Observable
class PresentationResultViewModel: ViewModel, NavigationBackable {

  // MARK: Lifecycle

  init(state: PresentationResult, context: AuthorizationRequestContext) {
    self.state = state
    self.context = context
    super.init()
  }

  // MARK: Internal

  let state: PresentationResult

  var isNavigationBackTriggered = false
  var destination: PresentationDestinations?

  var isReportAllowed: Bool {
    guard case .deny = state, isNonComplianceReportEnabled else { return false }
    return !context.isCheckApp
  }

  var hasRedirectUri: Bool {
    state.presentationResponse?.redirectUri != nil
  }

  var redirectInformationText: String? {
    guard hasRedirectUri else { return nil }
    guard case .dataTransmitted = state else {
      return L10n.tkPresentRedirectInformationBody(actorName)
    }
    return nil
  }

  var dataTransmittedBody: String {
    if hasRedirectUri {
      L10n.tkPresentResultDataTransmittedRedirectBody(actorName)
    } else {
      L10n.tkPresentResultDataTransmittedBody
    }
  }

  var finishButtonText: String {
    if hasRedirectUri {
      L10n.tkPresentRedirectInformationButton(actorName)
    } else {
      L10n.tkGlobalFinish
    }
  }

  var verifierDisplay: VerifierDisplay {
    context.getPreferredVerifierDisplay(considering: preferredUserLanguageCodes)
  }

  func retry() {
    isNavigationBackTriggered = true
  }

  func reportVerifier() {
    let evidence = PresentationActivityEvidence(context, createdAt: currentDate)
    let actor = NonComplianceActorDisplay(verifierDisplay)
    destination = context.hasVerifiedQuery
      ? .external(.declinedPresentationReport(evidence: evidence, actor: actor))
      : .external(.unregisteredPresentationReport(evidence: evidence, actor: actor))
  }

  func openRedirectUri(_ completion: @escaping () -> Void) {
    guard let redirectUri = state.presentationResponse?.redirectUri else { return }
    UIApplication.shared.open(redirectUri) { _ in
      completion()
    }
  }

  // MARK: Private

  private let context: AuthorizationRequestContext

  @ObservationIgnored @Injected(\.currentDate) private var currentDate: Date
  @ObservationIgnored @Injected(\.preferredUserLanguageCodes) private var preferredUserLanguageCodes: [UserLanguageCode]
  @ObservationIgnored @Injected(\.isNonComplianceReportEnabled) private var isNonComplianceReportEnabled: Bool

  private var actorName: String {
    verifierDisplay.name ?? L10n.tkPresentVerifierNameUnknown
  }

}

extension PresentationActivityEvidence {
  fileprivate init(_ context: AuthorizationRequestContext, createdAt: Date) {
    self.init(
      authorizationRequestJwt: context.authorizationRequestJWS.rawJWS,
      createdAt: createdAt,
      presentedCredentialIssuerDid: context.selectedCredential?.credential.issuer)
  }
}

extension NonComplianceActorDisplay {
  fileprivate init(_ display: VerifierDisplay) {
    self.init(name: display.name, image: display.logo)
  }
}
