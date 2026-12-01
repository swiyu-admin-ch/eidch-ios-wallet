import BITCore
import BITCredential
import BITCredentialShared
import FactoryKit
import Foundation

// MARK: - CompatibleCredentialViewModel

@MainActor
@Observable
final class CompatibleCredentialViewModel: ViewModel {

  // MARK: Lifecycle

  init(context: AuthorizationRequestContext) {
    self.context = context
  }

  // MARK: Internal

  var destination: PresentationDestinations?
  var credentialViewModels = [VerifiableCredentialViewModel]()

  var verifierDisplay: VerifierDisplay {
    context.getPreferredVerifierDisplay(considering: preferredUserLanguageCodes)
  }

  func didSelect(credential: VerifiableCredential) {
    guard let compatibleCredential = context.compatibleCredentials.first(where: { $0.id == credential.id }) else { return }
    context.selectedCredential = compatibleCredential
    if context.hasVerifiedQuery {
      destination = .requestReview(context)
    } else {
      destination = .unregisteredRequest(context)
    }
  }

  func updateCredentialViewModels(with colorScheme: String) {
    credentialViewModels = context.compatibleCredentials.map(\.credential).map {
      VerifiableCredentialViewModel(credential: $0, colorScheme: colorScheme)
    }
  }

  // MARK: Private

  private var context: AuthorizationRequestContext

  @ObservationIgnored @Injected(\.preferredUserLanguageCodes) private var preferredUserLanguageCodes: [UserLanguageCode]

}
