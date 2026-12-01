import BITCredential
import BITCredentialShared
import BITL10n
import BITNavigation
import BITNonCompliance
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - CredentialOfferView

struct CredentialOfferView: View {

  // MARK: Lifecycle

  init(credential: VerifiableCredential) {
    _viewModel = State(initialValue: Container.shared.credentialOfferViewModel(credential))
  }

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "credentialOfferContent"
    case acceptButton
    case declineButton
    case confirmDeclineContent
    case confirmDeclineButton
    case declineAndReportButton
    case cancelDeclineButton
    case card
    case claimsList
  }

  var body: some View {
    let isAlertPresented = Binding(
      get: { viewModel.alert != nil },
      set: { if !$0 { viewModel.alert = nil } })

    content
      .readSize(onChange: { size in
        compression = UICompressionStyle(height: size.height)
      })
      .ignoresSafeArea(edges: .top)
      .readSafeAreaInsets(onChange: { insets in
        topInset = insets.top
      })
      .animation(.spring(response: 0.45, dampingFraction: 0.85), value: viewModel.state)
      .accessibilityHidden(isLoading)
      .onAppear {
        if isLoading {
          announceLoading()
        }
      }
      .onChange(of: viewModel.state) { _, newState in
        guard newState != .loading else { return }
        cancelLoadingAnnouncement()
      }
      .navigate(to: $viewModel.destination)
      .navigationReturnToCheckpoint(trigger: $viewModel.isOfferAccepted, checkpoint: Checkpoints.home, value: HomeCheckpointsState.acceptCredential)
      .navigationReturnToCheckpoint(trigger: $viewModel.isOfferDeclined, checkpoint: Checkpoints.home, value: HomeCheckpointsState.declineCredential)
      .navigationReturnToCheckpoint(trigger: $viewModel.shouldReturnHomeAfterError, checkpoint: Checkpoints.home, value: nil)
      .navigationCheckpoint(NonComplianceCheckpoints.reportSubmitted) { submitted in
        navigator.returnToHomeSafely(with: submitted ? .nonComplianceReportSent : .declineCredential)
      }
      .confirmationDialog(viewModel.alert?.title ?? "", isPresented: isAlertPresented, titleVisibility: .visible) {
        Button(L10n.tkReceiveCredentialOfferConfirmIssuanceButtonSecondary, role: .destructive) {
          Task { await viewModel.confirmDecline() }
        }
        Button(L10n.tkReceiveCredentialOfferConfirmIssuanceButtonPrimary) {
          Task { await viewModel.accept(force: true) }
        }
        Button(L10n.tkGlobalCancel, role: .cancel) {}
      } message: {
        if let alert = viewModel.alert {
          Text(alert.message)
        }
      }
      .task {
        await viewModel.onAppear()
      }
      .navigationBarHidden(true)
      .onColorSchemeChange { scheme in
        viewModel.updateCredentialViewModel(with: scheme.rawValue)
      }
      .background(ThemingAssets.Background.secondary.swiftUIColor)
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator: Navigator
  @Environment(\.sizeCategory) private var sizeCategory
  @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverEnabled

  @State private var viewModel: CredentialOfferViewModel
  @State private var compression = UICompressionStyle.normal
  @State private var topInset = CGFloat.zero
  @State private var hasAnnouncedInitialLoading = false
  @State private var hasAnnouncedLongRunning = false
  @State private var longRunningAnnouncementTask: Task<Void, Never>?

  @Orientation private var orientation

  private var isLoading: Bool {
    viewModel.state == .loading
  }
}

// MARK: - Components

extension CredentialOfferView {
  private var confirmDeclineButton: some View {
    Button(action: { Task { await viewModel.confirmDecline() } }) {
      Text(L10n.tkReceiveDeclineOfferPrimaryButton)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.navyBlue)
    .controlSize(.large)
    .accessibilityLabel(L10n.tkReceiveDeclineOfferPrimaryButton)
    .accessibilityIdentifier(AccessibilityIdentifier.confirmDeclineButton.rawValue)
    .accessibilitySortPriority(AccessibilityPriority.x1.rawValue + AccessibilityPriority.x3.rawValue)
  }

  private var declineAndReportButton: some View {
    Button(action: { Task { await viewModel.confirmDeclineAndReportIssuer() } }) {
      Text(L10n.receiveDeclineOfferDeclineAndReportButton)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.bezeled)
    .controlSize(.large)
    .accessibilityLabel(L10n.receiveDeclineOfferDeclineAndReportButton)
    .accessibilityIdentifier(AccessibilityIdentifier.declineAndReportButton.rawValue)
    .accessibilitySortPriority(AccessibilityPriority.x1.rawValue + AccessibilityPriority.x4.rawValue)
  }

  private var cancelDeclineButton: some View {
    Button(action: viewModel.cancelDecline) {
      Text(L10n.tkGlobalCancel)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
    .foregroundStyle(ThemingAssets.Brand.Core.navyBlueLabel.swiftUIColor.opacity(0.7))
    .buttonStyle(.plain)
    .controlSize(.large)
    .accessibilityLabel(L10n.tkGlobalCancel)
    .accessibilityIdentifier(AccessibilityIdentifier.cancelDeclineButton.rawValue)
    .accessibilitySortPriority(AccessibilityPriority.x1.rawValue + AccessibilityPriority.x5.rawValue)
  }

  @ViewBuilder
  private var content: some View {
    if orientation.isPortrait {
      portraitLayout
    } else {
      landscapeLayout
    }
  }

  @ViewBuilder
  private var offerCard: some View {
    if let credentialViewModel = viewModel.credentialViewModel {
      CredentialCard(credentialViewModel)
        .controlSize(.large)
        .frame(maxWidth: .infinity)
        .accessibilityIdentifier(AccessibilityIdentifier.card.rawValue)
    }
  }

  private var declineContainer: some View {
    VStack {
      Spacer()
      VStack(spacing: .x3) {
        if sizeCategory < .accessibilityExtraLarge {
          Image(systemName: "questionmark.circle")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 56, height: 56)
            .foregroundStyle(ThemingAssets.Brand.Core.navyBlueLabel.swiftUIColor)
            .font(Font.title.weight(.ultraLight))
            .accessibilityHidden(true)
        }

        Text(L10n.tkReceiveDeclineOfferPrimary)
          .multilineTextAlignment(.center)
          .font(.custom.bodyEmphasized)
          .foregroundStyle(ThemingAssets.Brand.Core.navyBlueLabel.swiftUIColor)
          .accessibilitySortPriority(AccessibilityPriority.x1.rawValue + AccessibilityPriority.x1.rawValue)
          .accessibilityRespondsToUserInteraction(false)
        Text(L10n.tkReceiveDeclineOfferSecondary)
          .multilineTextAlignment(.center)
          .font(.custom.body)
          .foregroundStyle(ThemingAssets.Brand.Core.navyBlueLabel.swiftUIColor.opacity(0.8))
          .accessibilitySortPriority(AccessibilityPriority.x1.rawValue + AccessibilityPriority.x2.rawValue)
          .accessibilityRespondsToUserInteraction(false)
      }
      Spacer()

      declineButtons
        .padding(.top, .x4)
    }
    .padding(.vertical, compression.isCompressed ? .x2 : .x6)
    .frame(maxWidth: .infinity)
    .padding(compression.isCompressed ? .x4 : .x6)
    .background(ThemingAssets.Brand.Core.navyBlue.swiftUIColor)
    .clipShape(RoundedCorner(radius: .x8, corners: [.topLeft, .topRight]))
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(AccessibilityIdentifier.confirmDeclineContent.rawValue)
  }

  private var issuerHeader: some View {
    ZStack {
      if !isLoading, let actorCompliance = viewModel.actorCompliance {
        ActorHeaderView(
          issuer: viewModel.credentialViewModel?.issuerDisplay,
          actorCompliance: actorCompliance,
          topInset: topInset,
          onTapped: { actorInformation in
            navigator.navigate(to: InvitationDestinations.actorInformation(actorInformation))
          })
          .accessibilitySortPriority(AccessibilityPriority.x1.rawValue)
          .accessibilityPriorityFocus()
          .transition(.opacity)
      } else {
        issuerHeaderSkeleton
          .transition(.opacity)
      }
    }
    .animation(Animation.easeInOut(duration: 0.25), value: isLoading)
  }

  private var issuerHeaderSkeleton: some View {
    ActorHeaderView(placeholderIssuer: viewModel.credentialViewModel?.issuerDisplay, topInset: topInset)
      .redacted(reason: .placeholder)
      .allowsHitTesting(false)
      .accessibilityHidden(true)
  }

  private var subtitle: some View {
    Text(L10n.tkReceiveCredentialOfferHeaderSectionSecondary)
      .font(.custom.subheadline)
      .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
      .accessibilitySortPriority(AccessibilityPriority.x2.rawValue)
      .accessibilityRespondsToUserInteraction(false)
      .padding(.horizontal, .x4)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private var footerButtons: some View {
    ButtonSheet(colorConfig: .secondary) {
      AdaptiveButtonStack {
        AsyncButton(action: { await viewModel.accept() }) {
          Label(L10n.tkReceiveCredentialOfferButtonAccept, systemImage: "checkmark")
            .multilineTextAlignment(.center)
            .lineLimit(sizeCategory.isAccessibilityCategory ? 0 : 1)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.tertiary)
        .controlSize(.large)
        .accessibilityIdentifier(AccessibilityIdentifier.acceptButton.rawValue)
        .accessibilitySortPriority(AccessibilityPriority.x4.rawValue)
      } secondary: {
        Button(action: viewModel.decline) {
          Label(L10n.tkReceiveCredentialOfferButtonDecline, systemImage: "xmark")
            .multilineTextAlignment(.center)
            .lineLimit(sizeCategory.isAccessibilityCategory ? 0 : 1)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.primary)
        .controlSize(.large)
        .accessibilityIdentifier(AccessibilityIdentifier.declineButton.rawValue)
        .accessibilitySortPriority(AccessibilityPriority.x5.rawValue)
      }
    }
  }

  private var declineButtons: some View {
    Group {
      if viewModel.isIssuerReportAllowed {
        VStack(spacing: .x4) {
          confirmDeclineButton
          declineAndReportButton
          cancelDeclineButton
        }
      } else {
        AdaptiveButtonStack {
          confirmDeclineButton
        } secondary: {
          cancelDeclineButton
        }
      }
    }
    .frame(maxWidth: 450)
  }

  private func offerList(showsCard: Bool = true) -> some View {
    List {
      SectionView {
        subtitle
          .skeleton(isLoading)
          .listRowInsets(EdgeInsets())
          .listRowBackground(Color.clear)
          .listRowSeparator(.hidden)
          .accessibilitySortPriority(AccessibilityPriority.x3.rawValue)

        if showsCard {
          offerCard
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .accessibilitySortPriority(AccessibilityPriority.x3.rawValue)
        }
      }

      ClaimClusterSections(viewModel.credential.resolvedClusters)
        .redacted(reason: isLoading ? .placeholder : [])
        .accessibilityRespondsToUserInteraction(false)
    }
    .listSectionSpacing(.x4)
    .contentMargins(.top, 0, for: .scrollContent)
    .scrollContentBackground(.hidden)
    .accessibilityIdentifier(AccessibilityIdentifier.claimsList.rawValue)
  }

}

// MARK: - Accessibility Announcement

extension CredentialOfferView {
  private func announceLoading() {
    guard isVoiceOverEnabled else { return }
    guard !hasAnnouncedInitialLoading else { return }

    hasAnnouncedInitialLoading = true
    postLoadingAnnouncement(L10n.tkGlobalPleasewait)

    longRunningAnnouncementTask?.cancel()
    longRunningAnnouncementTask = Task { @MainActor in
      try? await Task.sleep(for: .seconds(10))
      guard !Task.isCancelled else { return }
      guard !hasAnnouncedLongRunning else { return }

      hasAnnouncedLongRunning = true
      postLoadingAnnouncement(L10n.tkGlobalStillworking)
    }
  }

  private func postLoadingAnnouncement(_ message: String) {
    AccessibilityNotification.Announcement(AttributedString(message)).post()
  }

  private func postHighPriorityAnnouncement(_ message: String) {
    var announcement = AttributedString(message)
    announcement.accessibilitySpeechAnnouncementPriority = .high
    AccessibilityNotification.Announcement(announcement).post()
  }

  private func cancelLoadingAnnouncement() {
    longRunningAnnouncementTask?.cancel()
    longRunningAnnouncementTask = nil
    hasAnnouncedInitialLoading = false
    hasAnnouncedLongRunning = false
  }
}

// MARK: - Portrait

extension CredentialOfferView {
  private var portraitLayout: some View {
    VStack(alignment: .leading, spacing: 0) {
      issuerHeader

      ZStack(alignment: .bottom) {
        offerList()
          .accessibilityHidden(viewModel.state == .decline)

        if viewModel.state == .decline {
          declineContainer
            .applyScrollViewIfNeeded()
            .transition(.move(edge: .bottom))
        }
      }
    }
    .safeAreaInset(edge: .bottom) {
      if viewModel.state == .result {
        footerButtons
          .transition(.asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .opacity))
      }
    }
    .ignoresSafeArea(edges: viewModel.state == .decline ? .bottom : [])
  }
}

// MARK: - Landscape

extension CredentialOfferView {
  @ViewBuilder
  private var landscapeLayout: some View {
    switch viewModel.state {
    case .loading,
         .result:
      credentialLandscapeContainer
    case .decline:
      declineLandscapeContainer
        .padding(.horizontal, .x3)
    }
  }

  private var credentialLandscapeContainer: some View {
    HStack(spacing: .x5) {
      credentialCard
        .accessibilitySortPriority(AccessibilityPriority.x3.rawValue)

      VStack(alignment: .leading, spacing: 0) {
        issuerHeader
          .padding(.bottom, .x3)
        offerList(showsCard: false)
      }
      .safeAreaInset(edge: .bottom) {
        if viewModel.state == .result {
          footerButtons
        }
      }
    }
  }

  private var credentialCard: some View {
    VStack {
      Spacer()
      offerCard
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
      Spacer()
    }
    .accessibilityElement(children: .contain)
    .accessibilityRespondsToUserInteraction(false)
  }

  private var declineLandscapeContainer: some View {
    VStack(spacing: 0) {
      issuerHeader
        .padding(.bottom, .x3)
      subtitle
        .padding(.bottom, .x4)
      declineContainer
    }
    .applyScrollViewIfNeeded()
    .ignoresSafeArea(edges: .bottom)
  }
}

#if DEBUG
#Preview {
  CredentialOfferView(credential: .Mock.sample)
}
#endif
