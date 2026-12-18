import BITCore
import BITOpenID
import BITTheming
import FactoryKit
import Foundation

// MARK: - PresentationErrorViewModel

@MainActor
@Observable
final class PresentationErrorViewModel: ViewModel {

  // MARK: Lifecycle

  init(dataset: ErrorDataset, context: AuthorizationRequestContext?) {
    self.dataset = dataset
    self.context = context
  }

  // MARK: Internal

  override var errorPrefix: String {
    "PRE"
  }

  let dataset: ErrorDataset

  private(set) var redirectUri: URL?
  var destination: PresentationDestinations?

  var isDeclining: Bool {
    declineState == .declining
  }

  func decline() async {
    guard let context, declineState == .idle else { return }

    declineState = .declining
    do {
      redirectUri = try await declinePresentationUseCase(context: context, recordDeclinedActivity: false)?.redirectUri
    } catch let error as PresentationResponseValidationError {
      let errorEvent = log(error)
      destination = .error(ErrorDataset.createInvalidRedirectUri(errorEvent), nil)
    } catch {
      _ = log(error)
    }
    declineState = .declined
  }

  // MARK: Private

  private enum DeclineState {
    case idle
    case declining
    case declined
  }

  private let context: AuthorizationRequestContext?
  private var declineState = DeclineState.idle

  @ObservationIgnored @Injected(\.declinePresentationUseCase) private var declinePresentationUseCase: DeclinePresentationUseCaseProtocol
}
