import FactoryKit
import SwiftUI

struct CredentialDestinationsView: View {

  // MARK: Lifecycle

  init(destination: CredentialDestinations) {
    self.destination = destination
  }

  // MARK: Internal

  var body: some View {
    switch destination {
    case .detail(let input):
      CredentialDetailView(credentialId: input.credentialId)
    case .refresh(let route):
      CredentialDetailUpdateView(credential: route.credential)
    case .issuanceType(let credentialId):
      IssuanceTypeView(credentialId: credentialId)
    case .external(let externalDestination):
      credentialExternalViewProvider?.view(for: externalDestination)
    }
  }

  // MARK: Private

  @Injected(\.credentialExternalViewProvider) private var credentialExternalViewProvider

  private let destination: CredentialDestinations
}
