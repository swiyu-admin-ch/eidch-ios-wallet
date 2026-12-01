import BITTheming
import SwiftUI

extension CredentialCard {

  @MainActor
  public init(
    _ viewModel: some CredentialCardViewModelProtocol,
    showsStatusBadge: Bool = true,
    colorSchemeOverride: ColorScheme? = nil)
  {
    self.init(
      name: viewModel.credentialDisplay?.name,
      summary: viewModel.credentialDisplay?.summary,
      background: viewModel.credentialDisplay?.backgroundColor,
      logoBase64: viewModel.credentialDisplay?.logoBase64,
      environment: viewModel.environment,
      statusBadgeLabel: showsStatusBadge ? viewModel.statusText : nil,
      statusBadgeImage: showsStatusBadge ? viewModel.statusImage : nil,
      statusBadgeStyle: showsStatusBadge ? viewModel.statusBadgeStyle : nil,
      colorSchemeOverride: colorSchemeOverride,
      style: viewModel.cardStyle)
  }
}
