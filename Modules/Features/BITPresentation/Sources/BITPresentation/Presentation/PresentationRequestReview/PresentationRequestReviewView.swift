import BITCredential
import BITCredentialShared
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - PresentationRequestReviewView

struct PresentationRequestReviewView: View {

  // MARK: Lifecycle

  init(context: AuthorizationRequestContext) {
    _viewModel = State(wrappedValue: Container.shared.presentationRequestReviewViewModel(context))
  }

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "presentationRequestReviewContent"
    case acceptButton
    case denyButton
    case unregisteredWarning
  }

  var body: some View {
    stateView
      .landscapeMaxWidth()
      .ignoresSafeArea(edges: .top)
      .readSafeAreaInsets(onChange: { insets in
        topInset = insets.top
      })
      .frame(maxWidth: .infinity)
      .background(ThemingAssets.Background.secondary.swiftUIColor)
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
      .onFirstAppear {
        Task {
          await viewModel.send(.onAppear)
        }
      }
      .onColorSchemeChange { scheme in
        viewModel.updateCredential(with: scheme.rawValue)
      }
      .navigationBarBackButtonHidden(viewModel.isBackButtonHidden)
      .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  @State private var viewModel: PresentationRequestReviewViewModel
  @State private var topInset: CGFloat = 0

  @ScaledMetric(relativeTo: .footnote) private var warningIconWidth: CGFloat = 11
  @ScaledMetric(relativeTo: .footnote) private var warningIconHeight: CGFloat = 14

  @ViewBuilder
  private var stateView: some View {
    switch viewModel.state {
    case .loading:
      loadingView
    case .result(let viewState):
      resultView(viewState)
    case .processing(let viewState):
      processingView(viewState)
    }
  }

  private var loadingView: some View {
    VStack {
      Spacer()
      ProgressView()
        .controlSize(.large)
      Spacer()
    }
  }

  private func actorHeader(_ verifierDisplay: VerifierDisplay) -> some View {
    ActorHeaderView(verifier: verifierDisplay, topInset: topInset, onTapped: showActorInformation)
  }

  private func send(_ event: PresentationRequestReviewViewModel.Event) {
    Task { await viewModel.send(event) }
  }

  private func showActorInformation(_ actorInformation: ActorInformation) {
    navigator.navigate(to: PresentationDestinations.actorInformation(actorInformation))
  }

  private func showClaimInformation(isSensitive: Bool, claimName: String) {
    navigator.navigate(to: PresentationDestinations.claimInformation(isSensitive: isSensitive, claimName: claimName))
  }
}

// MARK: - Result

extension PresentationRequestReviewView {
  private var unregisteredRequestWarning: some View {
    HStack(alignment: .top, spacing: .x2) {
      Assets.warningIcon.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(width: warningIconWidth, height: warningIconHeight, alignment: .top)
        .padding(.top, .x1)
        .accessibilityHidden(true)

      Text(L10n.tkPresentUnregisteredRequestWarning)
        .font(.custom.footnote)
    }
    .foregroundStyle(ThemingAssets.Component.Callout.Alert.symbol.swiftUIColor)
    .padding(.x4)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(ThemingAssets.Component.Callout.Alert.background.swiftUIColor)
    .clipShape(.rect(cornerRadius: .x2))
    .contentShape(.accessibility, .rect(cornerRadius: .x2))
    .overlay {
      RoundedRectangle(cornerRadius: .x2)
        .stroke(ThemingAssets.Component.Callout.Alert.border.swiftUIColor, lineWidth: 1)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(L10n.tkPresentUnregisteredRequestWarning)
    .accessibilityIdentifier(AccessibilityIdentifier.unregisteredWarning.rawValue)
  }

  private func resultView(_ viewState: PresentationRequestReviewState.Result) -> some View {
    let isAlertPresented = Binding(
      get: { viewModel.alert != nil },
      set: { if !$0 { viewModel.alert = nil } })

    return VStack(spacing: 0) {
      actorHeader(viewState.verifierDisplay)
        .accessibilitySortPriority(AccessibilityPriority.x1.rawValue)

      List {
        SectionView(title: L10n.tkPresentReviewCredentialDataSectionPrimary) {
          if !viewState.hasVerifiedQuery {
            unregisteredRequestWarning
              .listRowInsets(EdgeInsets(top: .x2, leading: .x4, bottom: 0, trailing: .x4))
              .listRowSeparator(.hidden)
          }

          CredentialSummaryWidget(credential: viewState.credential, claimBadges: viewState.claimBadges, claimInformationAction: showClaimInformation)
            .listRowInsets(EdgeInsets())
        }
        .groupedRowBackground()

        ClaimClusterSections(viewState.clusters)
      }
      .listSectionSpacing(.x4)
      .contentMargins(.top, .x3, for: .scrollContent)
      .scrollContentBackground(.hidden)
    }
    .safeAreaInset(edge: .bottom) {
      footerButtons(
        submitAction: { force in send(.submit(viewState, force)) },
        denyAction: { send(.deny) })
        .accessibilitySortPriority(AccessibilityPriority.x3.rawValue) // not fully working for now...
        .accessibilityElement(children: .contain)
    }
    .confirmationDialog(viewModel.alert?.title ?? "", isPresented: isAlertPresented, titleVisibility: .visible) {
      Button(L10n.tkPresentReviewConfirmPresentationButtonSecondary, role: .destructive) {
        send(.deny)
      }
      Button(L10n.tkPresentReviewConfirmPresentationButtonPrimary) {
        send(.submit(viewState, true))
      }
      Button(L10n.tkGlobalCancel, role: .cancel) {}
    } message: {
      if let alert = viewModel.alert {
        Text(alert.message)
      }
    }
  }

  private func footerButtons(submitAction: @escaping (Bool) -> Void, denyAction: @escaping () -> Void) -> some View {
    ButtonSheet(colorConfig: .secondary) {
      AdaptiveButtonStack {
        Button { submitAction(false) } label: {
          Label(L10n.tkPresentReviewPrimaryButton, systemImage: "checkmark")
            .frame(maxWidth: .infinity)
            .lineLimit(1)
        }
        .buttonStyle(.tertiary)
        .controlSize(.large)
        .accessibilityIdentifier(AccessibilityIdentifier.acceptButton.rawValue)
        .accessibilitySortPriority(AccessibilityPriority.x2.rawValue)
      } secondary: {
        Button(action: denyAction) {
          Label(L10n.tkPresentReviewSecondaryButton, systemImage: "xmark")
            .frame(maxWidth: .infinity)
            .lineLimit(1)
        }
        .buttonStyle(.primary)
        .controlSize(.large)
        .accessibilityIdentifier(AccessibilityIdentifier.denyButton.rawValue)
        .accessibilitySortPriority(AccessibilityPriority.x1.rawValue)
      }
    }
  }
}

// MARK: - Processing

extension PresentationRequestReviewView {
  private func processingView(_ viewState: PresentationRequestReviewState.Processing) -> some View {
    VStack {
      actorHeader(viewState.verifierDisplay)
        .padding(.bottom, .x3)

      VStack {
        Spacer()
        HStack(spacing: .x3) {
          Spacer()
          CredentialCard(viewState.credential, showsStatusBadge: false)
            .controlSize(.small)
          Spacer()
        }
        Spacer(minLength: .x4)
        loader(isMessagePresented: viewState.isMessagePresented, progress: viewState.progress)
      }
      .padding(.bottom, .x10)
      .padding(.horizontal, .x6)
      .background(ThemingAssets.Background.secondary.swiftUIColor)
      .clipShape(RoundedCorner(radius: .x8, corners: [.topLeft, .topRight]))
    }
    .applyScrollViewIfNeeded()
    .ignoresSafeArea(edges: .bottom)
  }

  private func loader(isMessagePresented: Bool, progress: Double?) -> some View {
    VStack(spacing: .x3) {
      if let progress {
        progressView(progress: progress)
      } else {
        ProgressView()
          .controlSize(.large)
      }

      if isMessagePresented {
        Text(L10n.tkPresentReviewLoading)
          .font(.custom.body)
          .accessibilityLabel(L10n.tkPresentReviewLoadingAlt)
      }
    }
    .tint(ThemingAssets.Brand.Core.navyBlue.swiftUIColor)
    .animation(.default, value: isMessagePresented)
  }

  private func progressView(progress: Double) -> some View {
    ProgressView(
      value: progress,
      label: {},
      currentValueLabel: {
        Text(progress.formatted(.percent.precision(.fractionLength(0))))
          .foregroundStyle(ThemingAssets.Brand.Accent.purple.swiftUIColor)
      })
      .progressViewStyle(.linearGradient)
      .frame(width: 240)
  }
}

#if DEBUG
#Preview {
  PresentationRequestReviewView(context: .Mock.vcSdJwtSample)
}
#endif
