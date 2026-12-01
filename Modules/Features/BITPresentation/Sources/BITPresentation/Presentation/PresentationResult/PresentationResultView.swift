import BITCore
import BITCredential
import BITCredentialShared
import BITL10n
import BITNavigation
import BITNonCompliance
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI

// MARK: - PresentationResultView

struct PresentationResultView: View {

  // MARK: Lifecycle

  init(state: PresentationResult, context: AuthorizationRequestContext) {
    _viewModel = State(wrappedValue: Container.shared.presentationResultViewModel((state, context)))
  }

  // MARK: Internal

  enum AccessibilityIdentifier: String {
    case content = "presentationResultContent"
    case dataTransmitted
    case finishButton
    case reportButton
  }

  var body: some View {
    VStack {
      ActorHeaderView(verifier: viewModel.verifierDisplay, topInset: topInset) { actorInformation in
        navigator.navigate(to: PresentationDestinations.actorInformation(actorInformation))
      }
      .padding(.bottom, .x3)
      stateView
    }
    .applyScrollViewIfNeeded()
    .toolbar(.hidden)
    .ignoresSafeArea(edges: .bottom)
    .ignoresSafeArea(edges: .top)
    .readSize(onChange: { size in
      compression = sizeCategory.isAccessibilityCategory ? .small : UICompressionStyle(height: size.height)
      availableWidth = size.width
    })
    .readSafeAreaInsets(onChange: { insets in
      topInset = insets.top
    })
    .background(ThemingAssets.Background.secondary.swiftUIColor)
    .onAppear(perform: {
      isAccessibilityTitleFocused = true
    })
    .navigationBack(onChangeOf: $viewModel.isNavigationBackTriggered)
    .navigate(to: $viewModel.destination)
    .navigationCheckpoint(NonComplianceCheckpoints.reportSubmitted) { submitted in
      guard submitted else { return }
      close(homeState: .nonComplianceReportSent)
    }
    .accessibilityElement(children: .contain)
    .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  var content: some View {
    VStack(spacing: 0) {
      switch viewModel.state {
      case .dataTransmitted:
        dataTransmittedView
      case .deny:
        denyView
      case .error(let errorEvent):
        errorMessages(title: L10n.tkPresentResultErrorPrimary, subtitle: L10n.tkPresentResultErrorSecondary, errorEvent: errorEvent)
      }

      if let redirectInformationText = viewModel.redirectInformationText {
        Text(redirectInformationText)
          .multilineTextAlignment(.center)
          .font(.custom.body)
          .foregroundStyle(viewModel.state.foregroundColor.opacity(0.7))
      }
    }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.sizeCategory) private var sizeCategory

  @State private var compression = UICompressionStyle.normal
  @State private var availableWidth: CGFloat = 0
  @State private var topInset: CGFloat = 0

  @AccessibilityFocusState(for: .voiceOver)
  private var isAccessibilityTitleFocused: Bool

  @State private var viewModel: PresentationResultViewModel

  private var stateView: some View {
    VStack {
      Spacer()
      if sizeCategory < .accessibilityExtraLarge {
        viewModel.state.icon
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 56, height: 56)
          .accessibilityHidden(true)
      }
      content
      Spacer(minLength: compression.isCompressed ? .x4 : .x6)
      buttons
    }
    .frame(maxWidth: .infinity)
    .padding(.top, compression.isCompressed ? .x4 : .x6)
    .padding(.bottom, .x10)
    .padding(.horizontal, .x6)
    .background(viewModel.state.backgroundColor)
    .clipShape(RoundedCorner(radius: .x8, corners: [.topLeft, .topRight]))
    .accessibilityElement(children: .contain)
  }

  private var denyView: some View {
    Text(L10n.tkPresentResultDeclinedPrimary)
      .multilineTextAlignment(.center)
      .font(.custom.body)
      .foregroundStyle(ThemingAssets.Brand.Core.navyBlueLabel.swiftUIColor)
      .padding(.bottom, compression.isCompressed ? .x2 : .x4)
      .accessibilityPriorityFocus()
  }

  private var dataTransmittedView: some View {
    VStack(spacing: .x1) {
      Text(L10n.tkPresentResultDataTransmittedTitle)
        .accessibilityAddTraits(.isHeader)
      Text(viewModel.dataTransmittedBody)
        .opacity(0.7)
    }
    .padding(.bottom, compression.isCompressed ? .x2 : .x4)
    .font(.custom.body)
    .multilineTextAlignment(.center)
    .foregroundStyle(ThemingAssets.Brand.Core.firGreenLabel.swiftUIColor)
    .accessibilityIdentifier(AccessibilityIdentifier.dataTransmitted.rawValue)
    .accessibilityPriorityFocus()
  }

  private var finishButton: some View {
    Button(action: primaryAction) {
      Text(viewModel.finishButtonText)
        .frame(maxWidth: .infinity)
    }
    .controlSize(.large)
    .accessibilityIdentifier(AccessibilityIdentifier.finishButton.rawValue)
  }

  @ViewBuilder
  private var denyButtons: some View {
    if viewModel.isReportAllowed {
      AdaptiveButtonStack {
        finishButton
          .buttonStyle(.primary)
          .environment(\.colorScheme, colorScheme == .dark ? .light : .dark)
      } secondary: {
        reportButton
      }
    } else {
      finishButton
        .buttonStyle(.navyBlue)
    }
  }

  private var reportButton: some View {
    Button(action: viewModel.reportVerifier) {
      Text(L10n.presentResultDeclinedReportButton)
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.secondary)
    .controlSize(.large)
    .accessibilityIdentifier(AccessibilityIdentifier.reportButton.rawValue)
  }

  private var errorButtons: some View {
    AdaptiveButtonStack {
      Button { viewModel.retry() } label: {
        Text(L10n.tkPresentResultErrorButtonRetry)
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.bezeled)
      .controlSize(.large)
    } secondary: {
      Button { close() } label: {
        Text(L10n.tkGlobalFinish)
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.plain)
      .controlSize(.large)
    }
  }

  @ViewBuilder
  private var buttons: some View {
    switch viewModel.state {
    case .dataTransmitted:
      finishButton
        .buttonStyle(.firGreen)
    case .deny:
      denyButtons
    case .error:
      errorButtons
    }
  }

  private func errorMessages(title: String, subtitle: String, errorEvent: AppErrorEvent) -> some View {
    VStack(spacing: .x1) {
      Text(title)
        .multilineTextAlignment(.center)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
      Text(subtitle)
        .multilineTextAlignment(.center)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor.opacity(0.7))
      Text(errorEvent.displayCode)
        .multilineTextAlignment(.center)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor.opacity(0.7))
    }
    .padding(.top, .x1)
    .accessibilityPriorityFocus()
  }

  private func primaryAction() {
    if viewModel.hasRedirectUri {
      viewModel.openRedirectUri { close() }
    } else {
      close()
    }
  }

  private func close(homeState: HomeCheckpointsState? = nil) {
    if navigator.canReturnToCheckpoint(PresentationCheckpoints.didFinish) {
      return navigator.returnToCheckpointSafely(PresentationCheckpoints.didFinish, value: viewModel.state)
    }

    if navigator.canReturnToCheckpoint(Checkpoints.home) {
      return navigator.returnToHomeSafely(with: homeState)
    }

    navigator.dismiss()
  }
}

extension PresentationResult {
  fileprivate var foregroundColor: Color {
    switch self {
    case .dataTransmitted:
      ThemingAssets.Brand.Core.firGreenLabel.swiftUIColor
    case .deny:
      ThemingAssets.Brand.Core.navyBlueLabel.swiftUIColor
    case .error:
      ThemingAssets.Label.primary.swiftUIColor
    }
  }

  fileprivate var backgroundColor: Color {
    switch self {
    case .dataTransmitted:
      ThemingAssets.Brand.Core.firGreen.swiftUIColor
    case .deny:
      ThemingAssets.Brand.Core.navyBlue.swiftUIColor
    case .error:
      ThemingAssets.Background.tertiary.swiftUIColor
    }
  }

  fileprivate var icon: Image {
    switch self {
    case .dataTransmitted:
      Assets.presentationDataTransmitted.swiftUIImage
    case .deny:
      Assets.presentationDeny.swiftUIImage
    case .error:
      Assets.presentationError.swiftUIImage
    }
  }

  fileprivate var sheetAccessibilityLabel: String {
    switch self {
    case .dataTransmitted,
         .deny:
      L10n.tkPresentResultConfirmAlt
    case .error:
      L10n.tkPresentResultWarningAlt
    }
  }
}

#if DEBUG
#Preview {
  PresentationResultView(state: .dataTransmitted(nil), context: .Mock.vcSdJwtSample)
}
#endif
