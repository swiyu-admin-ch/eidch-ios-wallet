import BITActivity
import BITCredential
import BITCredentialShared
import BITL10n
import BITNonCompliance
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - ActivityDetailView

struct ActivityDetailView: View {

  // MARK: Lifecycle

  init(_ activityId: UUID) {
    _viewModel = State(initialValue: Container.shared.activityDetailViewModel(activityId))
  }

  // MARK: Internal

  var body: some View {
    stateContent
      .background(ThemingAssets.Background.secondary.swiftUIColor.ignoresSafeArea())
      .navigationBar(.secondaryScroll, scrollEdgeAppearance: .secondary)
      .navigationTitle(L10n.tkActivityActivityDetailTitle)
      .navigationBarTitleDisplayMode(.inline)
      .navigationCheckpoint(NonComplianceCheckpoints.reportSubmitted) { submitted in
        guard submitted else { return }
        Task {
          await viewModel.send(.nonComplianceReportSent)
        }
      }
      .alert(isPresented: $viewModel.isDeleteConfirmationPresented) {
        Alert(
          title: Text(L10n.tkActivityActivityDetailDeleteConfirmationTitle),
          message: Text(L10n.tkActivityActivityDetailDeleteConfirmationBody),
          primaryButton: .destructive(Text(L10n.tkGlobalDelete), action: {
            Task {
              await viewModel.send(.activityDeletionConfirmed)
              navigator.returnToCheckpointSafely(ActivityCheckpoints.activities, value: true)
            }
          }),
          secondaryButton: .cancel(Text(L10n.tkGlobalCancel)))
      }
      .toast($viewModel.toast)
      .onColorSchemeChange { scheme in
        Task {
          await viewModel.send(.onColorSchemeChange(colorScheme: scheme.rawValue))
        }
      }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @State private var viewModel: ActivityDetailViewModel

  @ViewBuilder
  private var stateContent: some View {
    switch viewModel.state {
    case .loading:
      ProgressView()
        .controlSize(.large)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    case .result(let result):
      List {
        content(result: result)
      }
      .listSectionSpacing(.x4)
      .contentMargins(.top, .x2, for: .scrollContent)
      .scrollContentBackground(.hidden)
    case .error(let errorEvent):
      EmptyStateView(.errorEvent(errorEvent)) {}
    }
  }

  @ViewBuilder
  private func content(result: ActivityDetailState.Result) -> some View {
    let credential = result.credential

    SectionView {
      ActivityCell(result.activity, configuration: .compact)
    }
    .groupedRowBackground()

    SectionView(title: result.actor.title, footer: result.activity.type.actorTrustFooter) {
      ActorHeaderView(viewModel: result.actor.viewModel) { actorInformation in
        navigator.navigate(to: ActivityDetailInternalDestinations.actorInformation(actorInformation))
      }
      .listRowInsets(EdgeInsets())
    }
    .groupedRowBackground()

    if let title = result.activity.type.credentialInfoTitle {
      Text(title)
        .fontWeight(.medium)
        .font(.custom.title3)
        .padding(.top, .x4)
        .accessibilityAddTraits(.isHeader)
        .listRowBackground(Color.clear)
    }

    SectionView(title: L10n.tkActivityActivityDetailCredentialTitle, footer: L10n.tkActivityActivityDetailCredentialFooter) {
      HStack(alignment: .center, spacing: .x3) {
        CredentialCard(
          name: credential.name,
          summary: credential.summary,
          background: credential.backgroundColor,
          logoBase64: credential.logoBase64,
          environment: credential.environment)
          .controlSize(.mini)

        VStack(alignment: .leading, spacing: 0) {
          Text(credential.name ?? L10n.tkCredentialFallbackTitle)
            .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
            .font(.custom.body)

          if let summary = credential.summary {
            Text(summary)
              .font(.custom.body)
              .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
          }

          if let status = credential.displayedStatus, let text = credential.displayedStatusText {
            CredentialStatusBadge(label: text, image: status.statusImage)
              .badgeType(.plain(status.statusBadgeStyle))
              .font(.custom.caption1)
              .padding(.top, 2)
              .accessibilityLabel(credential.displayedStatusTextAlt ?? text)
          }
        }
        .accessibilityElement(children: .combine)
      }
    }
    .groupedRowBackground()

    if !credential.clusters.isEmpty {
      ClaimClusterSections(result.credential.clusters)
    }

    SectionView {
      if result.actor.isReportAllowed, let destination = viewModel.destination {
        ButtonCell(icon: ThemingAssets.flag.swiftUIImage, title: result.activity.type.reportActorButtonTitle, role: .destructive) {
          navigator.navigate(to: destination)
        }
      }

      ButtonCell(icon: Assets.trash.swiftUIImage, title: L10n.tkActivityActivityDetailDeleteEntryButton, role: .destructive) {
        Task {
          await viewModel.send(.deleteActivity)
        }
      }
    }
    .groupedRowBackground()
  }
}

#if DEBUG
#Preview {
  ActivityDetailView(UUID())
}
#endif
