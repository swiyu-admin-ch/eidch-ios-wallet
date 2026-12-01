import BITCredentialShared
import BITL10n
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

struct CredentialDetailUpdateView: View {

  // MARK: Lifecycle

  init(credential: CredentialProtocol) {
    _viewModel = State(initialValue: Container.shared.credentialDetailUpdateViewModel(credential))
  }

  // MARK: Internal

  var body: some View {
    List {
      SectionView {
        HeaderCell(
          image: Assets.credentialUpdate.swiftUIImage,
          title: viewModel.title,
          bodyText: viewModel.body)
      }
      .groupedRowBackground()

      if viewModel.isRefreshable {
        SectionView(footer: viewModel.isUpdateEnabled ? nil : L10n.tkDisplayrefreshButtonFooter) {
          Button(action: { Task { await buttonAction(navigator) } }) {
            Text(L10n.tkDisplayrefreshButtonPrimarybutton)
              .font(.custom.body)
              .multilineTextAlignment(.leading)
              .frame(maxWidth: .infinity, alignment: .leading)
          }
          .tint(.blue)
          .disabled(!viewModel.isUpdateEnabled)
          .accessibilityIdentifier(AccessibilityIdentifier.refreshPrimaryButton.rawValue)
        }
        .groupedRowBackground()
      }

      IssuanceDateSection(
        sectionTitle: viewModel.issuanceDateSectionTitle,
        cellTitle: viewModel.issuanceDateCellTitle,
        date: viewModel.issuanceDate)

      if let issuer = viewModel.issuerDisplay {
        SectionView(title: L10n.tkActivityActivityDetailIssuerTitle) {
          IssuerCell(issuer: issuer)
        }
        .groupedRowBackground()
      }
    }
    .listSectionSpacing(.x3)
    .contentMargins(.top, .x2, for: .scrollContent)
    .scrollContentBackground(.hidden)
    .skeleton(viewModel.isSkeletonPresented)
    .disabled(viewModel.isLoading || viewModel.isSkeletonPresented)
    .loadingOverlay(
      isPresented: viewModel.isLoading,
      message: L10n.tkDisplayrefreshLoadingTitle,
      accessibility: .voiceOver())
    .overlay(alignment: .top) {
      if let errorCode = viewModel.errorCode {
        Notification(
          systemImageName: "exclamationmark.triangle",
          imageColor: ThemingAssets.Brand.Core.swissRed.swiftUIColor,
          title: L10n.tkErrorGenericPrimary,
          titleColor: ThemingAssets.Brand.Core.swissRed.swiftUIColor,
          content: L10n.tkErrorGenericSecondary + " (\(errorCode))",
          contentColor: ThemingAssets.Label.secondary.swiftUIColor,
          closeAction: viewModel.hideError,
          background: ThemingAssets.Brand.Bright.swissRed.swiftUIColor,
          closeButtonStyle: .secondary)
          .padding(.horizontal, .x4)
          .padding(.top, .x4)
          .accessibilityElement(children: .combine)
          .accessibilityIdentifier(AccessibilityIdentifier.refreshErrorNotification.rawValue)
          .transition(.move(edge: .top).combined(with: .opacity))
      }
    }
    .animation(.easeInOut(duration: 0.2), value: viewModel.errorCode != nil)
    .accessibilityIdentifier(AccessibilityIdentifier.refreshContent.rawValue)
    .background(ThemingAssets.Background.secondary.swiftUIColor.ignoresSafeArea())
    .navigationTitle(L10n.tkDisplayrefreshTitle)
    .navigationBarTitleDisplayMode(.inline)
    .task {
      await viewModel.checkCredentialRefreshability()
    }
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case refreshContent = "credentialDetailRefreshContent"
    case refreshPrimaryButton = "credentialDetailRefreshPrimaryButton"
    case refreshErrorNotification = "credentialDetailRefreshErrorNotification"
  }

  @Environment(\.navigator) private var navigator

  @State private var viewModel: CredentialDetailUpdateViewModel

  private func buttonAction(_ navigator: Navigator) async {
    await viewModel.primaryAction { refreshedCredential in
      navigator.returnToCheckpoint(CredentialDetailCheckpoints.refreshedCredential, value: refreshedCredential)
    }
  }

}
