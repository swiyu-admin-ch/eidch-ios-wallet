import BITCore
import BITNavigation
import BITPresentation
import BITTheming
import FactoryKit
import Foundation

@MainActor
@Observable
final class LegalRepresentantVerificationViewModel: ViewModel, NavigationBackable {

  // MARK: Lifecycle

  init(caseId: String) {
    self.caseId = caseId
  }

  // MARK: Internal

  var destination: EIDRequestDestinations?
  var isNavigationCloseTriggered = false
  var isNavigationBackTriggered = false

  func startVerification() async {
    do {
      let context = try await getLegalRepresentantAuthorizationRequestContextUseCase.execute(for: caseId)
      destination = .external(.presentation(context))
    } catch SIDRepositoryError.legalRepresentantNotRequired {
      await openConsentState()
    } catch {
      handleError(error)
    }
  }

  func close() {
    isNavigationCloseTriggered = true
    coordinator.cleanup()
  }

  func finish(with state: PresentationResult) async {
    switch state {
    case .dataTransmitted: await openConsentState()
    default: close()
    }
  }

  // MARK: Private

  private let caseId: String

  @ObservationIgnored @Injected(\.getLegalRepresentantAuthorizationRequestContextUseCase) private var getLegalRepresentantAuthorizationRequestContextUseCase
  @ObservationIgnored @Injected(\.updateEIDRequestCaseStatusUseCase) private var updateEIDRequestCaseStatusUseCase
  @ObservationIgnored @Injected(\.eidRequestFlowCoordinator) private var coordinator

  private func openConsentState() async {
    do {
      let requestCase = try await updateEIDRequestCaseStatusUseCase.execute(for: caseId)
      let state = try RequestCaseViewState(requestCase)

      if case .unknown = state {
        return close()
      }

      destination = .legalRepresentantConsentState(state: state)
    } catch {
      handleError(error)
    }
  }

  private func handleError(_ error: Error) {
    destination = .error(.retry(log(error), { [weak self] _ in
      self?.errorCallback(error)
    }))
  }

  private func errorCallback(_ error: Error) {
    switch error {
    case SIDRepositoryError.unknownError:
      back()
    default:
      close()
    }
  }

  private func back() {
    isNavigationBackTriggered = true
  }
}
