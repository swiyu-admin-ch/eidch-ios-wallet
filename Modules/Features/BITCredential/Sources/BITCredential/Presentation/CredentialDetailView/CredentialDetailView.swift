import BITActivity
import BITCore
import BITCredentialShared
import BITL10n
import BITNavigation
import BITNonCompliance
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - CredentialDetailView

struct CredentialDetailView: View {

  // MARK: Lifecycle

  init(credentialId: UUID) {
    _viewModel = State(initialValue: Container.shared.credentialDetailViewModel(credentialId))
  }

  // MARK: Internal

  var body: some View {
    content
      .alert(isPresented: $viewModel.isDeleteCredentialAlertPresented) {
        Alert(
          title: Text(L10n.tkDisplaydeleteCredentialdeleteTitle),
          message: Text(L10n.tkDisplaydeleteCredentialdeleteBody),
          primaryButton: .destructive(Text(L10n.tkGlobalDelete), action: {
            Task {
              await viewModel.deleteCredential()
            }
          }),
          secondaryButton: .cancel(Text(L10n.tkGlobalCancel)))
      }
      .loadingOverlay(isPresented: viewModel.isLoading)
      .navigationBar(.secondaryScroll, scrollEdgeAppearance: .secondary)
      .toast($viewModel.toast, position: .top)
      .navigationCheckpoint(CredentialDetailCheckpoints.refreshedCredential) { _ in
        Task { await viewModel.handleCredentialRefreshed() }
      }
      .navigationCheckpoint(NonComplianceCheckpoints.reportSubmitted) { submitted in
        viewModel.handleNonComplianceReport(submitted: submitted)
      }
      .navigationBarBackButtonHidden()
      .navigationTitle(viewModel.credentialViewModel?.credentialDisplay?.name ?? "")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        navigationToolbar
      }
      .navigationDismiss(trigger: $viewModel.isCredentialDeleted, sending: .deletedCredential)
      .task {
        await viewModel.onAppear()
        isNavigationBarAccessibilityHidden = false
      }
      .onColorSchemeChange { scheme in
        viewModel.updateCredentialViewModel(with: scheme.rawValue)
      }
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case content = "credentialDetailContent"
    case closeButton
    case menuButton
    case refreshButton
    case deleteButton
    case card
    case reportIssuerButton
  }

  @Environment(\.navigator) private var navigator

  @State private var viewModel: CredentialDetailViewModel
  @State private var isNavigationBarAccessibilityHidden = true

  @Orientation private var orientation

  @ToolbarContentBuilder
  private var navigationToolbar: some ToolbarContent {
    ToolbarItem(placement: .navigationBarLeading) {
      if let credentialViewModel = viewModel.credentialViewModel {
        menu(credentialViewModel)
      }
    }

    ToolbarItem(placement: .navigationBarTrailing) {
      Button(action: { navigator.dismiss() }, label: {
        Image(systemName: "xmark")
      })
      .accessibilityLabel(L10n.tkGlobalClosedetailsAlt)
      .accessibilityIdentifier(AccessibilityIdentifier.closeButton.rawValue)
    }
  }

  @ViewBuilder
  private var content: some View {
    if let errorEvent = viewModel.errorEvent {
      EmptyStateView(.errorEvent(errorEvent)) {}
    } else if orientation.isPortrait {
      portraitLayout
    } else {
      landscapeLayout
    }
  }

  private var portraitLayout: some View {
    List {
      if let credentialViewModel = viewModel.credentialViewModel {
        if viewModel.isBatchPrivacyWarningVisible {
          SectionView {
            BatchCredentialPrivacyWarning(credentialId: credentialViewModel.credential.id)
              .listRowInsets(EdgeInsets())
          }
          .listRowBackground(Color.clear)
        }

        SectionView {
          CredentialCard(credentialViewModel)
            .accessibilityIdentifier(AccessibilityIdentifier.card.rawValue)
            .controlSize(.large)
            .listRowInsets(EdgeInsets())
        }
        .listRowBackground(Color.clear)
      }

      contentSection()
    }
    .refreshable {
      await viewModel.refresh()
    }
    .listSectionSpacing(.x4)
    .contentMargins(.top, .x2, for: .scrollContent)
    .scrollContentBackground(.hidden)
    .background(ThemingAssets.Background.secondary.swiftUIColor.ignoresSafeArea())
    .accessibilityPriorityFocus()
  }

  private var landscapeLayout: some View {
    HStack(alignment: .top, spacing: .x6) {
      if let credentialViewModel = viewModel.credentialViewModel {
        CredentialCard(credentialViewModel)
          .accessibilityIdentifier(AccessibilityIdentifier.card.rawValue)
          .controlSize(.large)
      }

      List {
        if let credential = viewModel.credentialViewModel?.credential, viewModel.isBatchPrivacyWarningVisible {
          SectionView {
            BatchCredentialPrivacyWarning(credentialId: credential.id)
              .listRowInsets(EdgeInsets())
          }
          .listRowBackground(Color.clear)
        }

        contentSection()
      }
      .refreshable {
        await viewModel.refresh()
      }
      .listSectionSpacing(.x4)
      .scrollContentBackground(.hidden)
      .accessibilityPriorityFocus()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .background(ThemingAssets.Background.secondary.swiftUIColor.ignoresSafeArea())
  }
}

// MARK: - Components

extension CredentialDetailView {
  @ViewBuilder
  private func contentSection() -> some View {
    switch viewModel.credentialViewModel {
    case let verifiableCredential as VerifiableCredentialViewModel:
      verifiableCredentialContent(verifiableCredential)
    case let deferredCredential as DeferredCredentialViewModel:
      DeferredCredentialDetailContent(
        progressionState: deferredCredential.credential.progressionState,
        deleteAction: { viewModel.isDeleteCredentialAlertPresented.toggle() })
    default: EmptyView()
    }
  }

  private func menu(_ credentialViewModel: CredentialCardViewModelProtocol) -> some View {
    Menu {
      if credentialViewModel is VerifiableCredentialViewModel {
        Section {
          Button(action: {
            if let credential = viewModel.credential {
              navigator.navigate(to: CredentialDestinations.refresh(CredentialDetailRefreshInput(credential: credential)))
            }
          }, label: {
            Text(L10n.tkDisplayrefreshMenuPrimarybutton)
          })
          .accessibilityLabel(L10n.tkDisplayrefreshMenuPrimarybutton)
          .accessibilityIdentifier(AccessibilityIdentifier.refreshButton.rawValue)
        }
      }

      Button(role: .destructive, action: {
        viewModel.isDeleteCredentialAlertPresented.toggle()
      }, label: {
        Label(L10n.tkDisplaydeleteCredentialmenuPrimarybutton, systemImage: "trash")
      })
      .accessibilityLabel(L10n.tkDisplaydeleteCredentialmenuPrimarybutton)
      .accessibilityIdentifier(AccessibilityIdentifier.deleteButton.rawValue)
    } label: {
      Image(systemName: "ellipsis")
        .accessibilityHidden(true)
    }
    .menuOrder(.fixed)
    .accessibilityHidden(isNavigationBarAccessibilityHidden)
    .accessibilityLabel(L10n.tkGlobalMoreoptionsAlt)
    .accessibilityIdentifier(AccessibilityIdentifier.menuButton.rawValue)
    .accessibilityActions {
      if credentialViewModel is VerifiableCredentialViewModel {
        Button(L10n.tkDisplayrefreshMenuPrimarybutton) {
          if let credential = viewModel.credential {
            navigator.navigate(to: CredentialDestinations.refresh(CredentialDetailRefreshInput(credential: credential)))
          }
        }
      }

      Button(L10n.tkDisplaydeleteCredentialmenuPrimarybutton) {
        viewModel.isDeleteCredentialAlertPresented.toggle()
      }
    }
  }
}

// MARK: - Verifiable Credential

extension CredentialDetailView {
  @ViewBuilder
  private func verifiableCredentialContent(_ verifiableCredentialViewModel: VerifiableCredentialViewModel) -> some View {
    SectionView(title: L10n.tkActivityLatestActivitiesTitle) {
      RecentActivitiesWidget(
        viewModel.activities,
        credentialId: verifiableCredentialViewModel.credential.id,
        isActivityHistoryEnabled: viewModel.isActivityHistoryEnabled)
    }
    .groupedRowBackground()

    ClaimClusterSections(verifiableCredentialViewModel.credential.resolvedClusters)

    if let issuer = verifiableCredentialViewModel.issuerDisplay {
      SectionView(title: L10n.credentialIssuanceSectionTitle) {
        IssuerSection(
          issuer: issuer,
          credentialId: verifiableCredentialViewModel.credential.id,
          isBatchPrivacyWarningVisible: viewModel.isBatchPrivacyWarningVisible,
          title: verifiableCredentialViewModel.issuanceTypeTitle,
          issuanceDate: verifiableCredentialViewModel.issuanceDate)
      }
      .groupedRowBackground()
    }

    if viewModel.isIssuerReportAvailable {
      SectionView {
        ButtonCell(icon: ThemingAssets.flag.swiftUIImage, title: L10n.credentialReportIssuerButton, role: .destructive) {
          Task {
            guard let destination = await viewModel.issuerReport() else { return }
            navigator.navigate(to: CredentialDestinations.external(destination))
          }
        }
        .accessibilityIdentifier(AccessibilityIdentifier.reportIssuerButton.rawValue)
      }
      .groupedRowBackground()
    }
  }
}

#if DEBUG
#Preview {
  CredentialDetailView(credentialId: VerifiableCredential.Mock.sample.id)
}
#endif
