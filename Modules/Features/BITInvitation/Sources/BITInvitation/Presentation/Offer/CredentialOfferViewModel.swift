import BITCore
import BITCredential
import BITCredentialShared
import BITNavigation
import BITNonCompliance
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - CredentialOfferViewModel

@MainActor
@Observable
final class CredentialOfferViewModel: ViewModel {

  // MARK: Lifecycle

  init(credential: VerifiableCredential) {
    self.credential = credential
  }

  // MARK: Internal

  enum State: Equatable {
    case result
    case loading
    case decline
  }

  private(set) var credential: VerifiableCredential
  var actorComplianceResult: ActorComplianceResult?

  var state = State.loading
  var credentialViewModel: VerifiableCredentialViewModel?
  var alert: CredentialOfferAlert?
  var destination: InvitationDestinations?

  var isOfferAccepted = false
  var isOfferDeclined = false
  var shouldReturnHomeAfterError = false

  var isIssuerReportAllowed: Bool {
    isNonComplianceReportEnabled
  }

  var actorCompliance: ActorCompliance? {
    actorComplianceResult?.compliance
  }

  func onAppear() async {
    do {
      if credential.clusters.isEmpty, let credentialWithClaims = try await getCredentialDetailUseCase(id: credential.id) as? VerifiableCredential {
        credential = credentialWithClaims
      }
      if actorComplianceResult == nil {
        actorComplianceResult = try await checkIdentityTrustAndActorComplianceUseCase(for: credential)
      }
      state = .result
    } catch {
      handleError(error)
    }
  }

  func updateCredentialViewModel(with colorScheme: String) {
    credentialViewModel = VerifiableCredentialViewModel(credential: credential, colorScheme: colorScheme)
  }

  func confirmAccept() async {
    guard let actorComplianceResult else { return }
    do {
      try await acceptCredentialUseCase(credential, complianceStatement: actorComplianceResult.statement)
      isOfferAccepted = true
    } catch {
      handleError(error)
    }
  }

  func confirmDecline() async {
    await declineOffer { isOfferDeclined = true }
  }

  func confirmDeclineAndReportIssuer() async {
    let evidence = NonComplianceIssuerEvidence(credential: credential)
    await declineOffer {
      destination = .external(.declinedOfferReport(
        evidence: evidence,
        actor: credential.issuerDisplays
          .findActorDisplayWithFallback()
          .map { NonComplianceActorDisplay(name: $0.name, image: $0.image) }))
    }
  }

  func accept(force: Bool = false) async {
    alert = nil

    if !force, case .notCompliant = actorCompliance {
      alert = .nonCompliantActor
    } else {
      await confirmAccept()
    }
  }

  func decline() {
    state = .decline
  }

  func cancelDecline() {
    state = .result
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.deleteCredentialUseCase) private var deleteCredentialUseCase: DeleteCredentialUseCaseProtocol
  @ObservationIgnored @Injected(\.acceptCredentialUseCase) private var acceptCredentialUseCase: AcceptCredentialUseCaseProtocol
  @ObservationIgnored @Injected(\.checkIdentityTrustAndActorComplianceUseCase) private var checkIdentityTrustAndActorComplianceUseCase: CheckIdentityTrustAndActorComplianceUseCaseProtocol
  @ObservationIgnored @Injected(\.isNonComplianceReportEnabled) private var isNonComplianceReportEnabled: Bool
  @ObservationIgnored @Injected(\.getCredentialDetailUseCase) private var getCredentialDetailUseCase: GetCredentialDetailUseCaseProtocol

  private func declineOffer(onSuccess: () -> Void) async {
    do {
      try await deleteCredentialUseCase.execute(credential)
      onSuccess()
    } catch {
      handleError(error)
    }
  }

  private func handleError(_ error: Error) {
    let errorEvent = log(error)
    destination = .offerError(ErrorDataset(errorEvent), Callback<Void> { [weak self] in
      Task { @MainActor in
        self?.shouldReturnHomeAfterError = true
      }
    }, nil)
  }
}
