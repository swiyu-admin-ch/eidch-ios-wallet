import BITCore
import BITNavigation
import BITOpenID
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI

@MainActor
@Observable
final class NoCompatibleCredentialViewModel: ViewModel {

  // MARK: Lifecycle

  init(context: AuthorizationRequestContext) {
    self.context = context
  }

  // MARK: Internal

  var destination: PresentationDestinations?

  var verifierDisplay: VerifierDisplay {
    context.getPreferredVerifierDisplay(considering: preferredUserLanguageCodes)
  }

  func declineRequest(_ navigator: Navigator) async {
    do {
      let presentationResponse = try await declinePresentationUseCase(context: context)
      try? await Task.sleep(nanoseconds: declinePresentationRequestDelay)
      guard let presentationResponse, presentationResponse.redirectUri != nil else {
        navigator.returnToHomeSafely()
        return
      }
      destination = .result(.deny(presentationResponse), context)
    } catch let error as PresentationResponseValidationError {
      let errorCode = log(error)
      destination = .error(ErrorDataset.createInvalidRedirectUri(errorCode), nil)
    } catch {
      _ = log(error)
      navigator.returnToHomeSafely()
    }
  }

  // MARK: Private

  private let context: AuthorizationRequestContext

  @ObservationIgnored @Injected(\.declinePresentationRequestDelay) private var declinePresentationRequestDelay
  @ObservationIgnored @Injected(\.preferredUserLanguageCodes) private var preferredUserLanguageCodes: [UserLanguageCode]
  @ObservationIgnored @Injected(\.declinePresentationUseCase) private var declinePresentationUseCase: DeclinePresentationUseCaseProtocol
}
