import BITL10n
import BITTheming
import NavigatorUI
import SwiftUI

// MARK: - RecentActivitiesWidget

public struct RecentActivitiesWidget: View {

  // MARK: Lifecycle

  public init(_ activities: [ActivityCellViewModel], credentialId: UUID, isActivityHistoryEnabled: Bool) {
    self.activities = activities
    self.credentialId = credentialId
    self.isActivityHistoryEnabled = isActivityHistoryEnabled
  }

  // MARK: Public

  public var body: some View {
    Group {
      if !activities.isEmpty {
        ForEach(activities) { viewModel in
          NavigationLink(to: ActivityDestinations.activityDetail(activityId: viewModel.id)) {
            ActivityCell(viewModel)
          }
        }

        NavigationLink(to: ActivityDestinations.activities(credentialId: credentialId)) {
          Text(L10n.tkActivityLatestActivitiesEntireHistory)
            .font(.custom.body)
            .multilineTextAlignment(.leading)
            .foregroundColor(ThemingAssets.Label.primary.swiftUIColor)
            .padding(.leading, leadingIconSize + .x3)
        }
      } else {
        emptyState
      }
    }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @ScaledMetric(relativeTo: .body) private var leadingIconSize: CGFloat = 30

  private let credentialId: UUID
  private let isActivityHistoryEnabled: Bool
  private let activities: [ActivityCellViewModel]

  @ViewBuilder
  private var emptyState: some View {
    ActivityEmptyCell(isActivityHistoryEnabled: isActivityHistoryEnabled)

    if !isActivityHistoryEnabled {
      Button(action: { navigator.navigate(to: ActivityDestinations.settings) }) {
        Text(L10n.tkActivityLatestActivitiesGoToSettings)
          .font(.custom.body)
          .multilineTextAlignment(.leading)
          .foregroundColor(ThemingAssets.Brand.Accent.link.swiftUIColor)
          .padding(.leading, leadingIconSize + .x7)
      }
    }
  }
}

#if DEBUG
#Preview {
  ZStack {
    ThemingAssets.Background.secondary.swiftUIColor.ignoresSafeArea()
    VStack {
      RecentActivitiesWidget([ActivityCellViewModel(listItem: .Mock.issuance), ActivityCellViewModel(listItem: .Mock.acceptedPresentation)], credentialId: UUID(), isActivityHistoryEnabled: true)
      RecentActivitiesWidget([], credentialId: UUID(), isActivityHistoryEnabled: false)
    }
  }
}
#endif
