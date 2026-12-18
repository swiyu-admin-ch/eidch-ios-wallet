import BITL10n
import BITNavigation
import BITTheming
import FactoryKit
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - WalletPairingListView

struct WalletPairingListView: View {

  // MARK: Lifecycle

  init(caseId: String) {
    _viewModel = State(initialValue: Container.shared.walletPairingListViewModel(caseId))
  }

  // MARK: Internal

  var body: some View {
    List {
      header()
      if viewModel.isInitialLoading {
        initialLoadingSections()
          .transition(.opacity)
      } else {
        Group {
          if viewModel.shouldShowCurrentDeviceSection {
            sectionCurrentDevice()
          }
          sectionAdditionalDevices()
        }
        .transition(.opacity)
      }
    }
    .listStyle(.plain)
    .safeAreaInset(edge: .bottom) {
      if viewModel.isInitialLoading {
        loadingFooter()
          .transition(.opacity)
      } else {
        footer()
          .transition(.opacity)
      }
    }
    .navigationBarBackButtonHidden(viewModel.isBackButtonHidden)
    .defaultEidRequestToolbar(onClose: viewModel.stopPolling)
    .frame(maxWidth: 568)
    .toast($viewModel.toast)
    .animation(.easeInOut(duration: animationDuration), value: viewModel.currentDevicePairingState)
    .animation(.easeInOut(duration: animationDuration), value: viewModel.shouldShowCurrentDeviceSection)
    .animation(.easeInOut(duration: animationDuration), value: viewModel.isLimitReached)
    .animation(.easeInOut(duration: animationDuration), value: viewModel.pairedDevicesCounter)
    .animation(.easeInOut(duration: animationDuration), value: viewModel.isInitialLoading)
    .onFirstAppear {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
        isHeaderFocused = true
      }
    }
    .task {
      await viewModel.fetchStatus()
    }
    .navigate(to: $viewModel.destination)
  }

  // MARK: Private

  @AccessibilityFocusState private var isHeaderFocused: Bool

  @State private var viewModel: WalletPairingListViewModel

  private let animationDuration = 0.25

  private func header() -> some View {
    Section {
      VStack(alignment: .leading, spacing: .x6) {
        Text(L10n.eidRequestWalletPairingMultipleDevicesTitle)
          .font(.custom.title)
          .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)
          .fixedSize(horizontal: false, vertical: true)
          .accessibilityHeading(.h1)
          .accessibilityAddTraits(.isHeader)
          .accessibilityFocused($isHeaderFocused)
        Text(L10n.eidRequestWalletPairingMultipleDevicesBody)
          .font(.custom.body)
          .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
      }
      .multilineTextAlignment(.leading)
    }
    .listSectionSeparator(.hidden)
  }

  private func sectionAdditionalDevices() -> some View {
    Section {
      if viewModel.pairedDevicesCounter > 0 {
        HStack {
          Text(L10n.eidRequestWalletPairingMultipleDevicesOtherDevicesCounterBody(viewModel.pairedDevicesCounter))
          Spacer()
          checkmark()
        }
        .transition(.opacity)
        .accessibilityElement(children: .combine)
        .padding(.vertical, .x2)
      }

      if !viewModel.isLimitReached {
        VStack {
          Button {
            Task {
              await viewModel.pairDevice(.other)
            }
          } label: {
            Text(L10n.eidRequestWalletPairingMultipleDevicesOtherDevicesButton)
              .foregroundStyle(ThemingAssets.Brand.Accent.link.swiftUIColor)
          }
          .transition(.opacity)
          .padding(.vertical, .x2)
        }
      }
    }
    header: { sectionHeader(L10n.eidRequestWalletPairingMultipleDevicesOtherDevicesSectionTitle) }
    footer: {
      if viewModel.isLimitReached {
        Text(L10n.eidRequestWalletPairingMultipleDevicesOtherDevicesLimitReachedNote)
          .font(.custom.footnote)
          .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
          .padding(.top, .x1)
          .listRowSeparator(.hidden, edges: .bottom)
          .transition(.opacity)
      }
    }
  }

  private func footer() -> some View {
    ButtonSheet {
      Button(action: viewModel.primaryAction, label: {
        Text(L10n.eidRequestWalletPairingMultipleDevicesButton)
          .frame(maxWidth: .infinity)
      })
      .buttonStyle(.primary)
      .controlSize(.large)
      .disabled(viewModel.isPrimaryButtonDisabled)
    }
  }

  private func loadingFooter() -> some View {
    ButtonSheet {
      HStack(spacing: .x3) {
        ProgressView()
          .controlSize(.small)
        Text(L10n.eidRequestWalletPairingMultipleDevicesCurrentDeviceBody)
          .font(.custom.body)
      }
      .frame(maxWidth: .infinity)
      .padding(.vertical, .x3)
    }
    .accessibilityElement(children: .combine)
  }

  private func sectionHeader(_ text: String) -> some View {
    Text(text)
      .font(.custom.footnoteEmphasized)
      .textCase(.uppercase)
      .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
      .padding(.bottom, .x1)
  }

  private func checkmark() -> some View {
    Image(systemName: "checkmark.circle.fill")
      .foregroundStyle(ThemingAssets.Brand.Core.firGreen.swiftUIColor)
      .accessibilityHidden(true)
  }

}

// MARK: - Pair current device components

extension WalletPairingListView {

  @ViewBuilder
  private func initialLoadingSections() -> some View {
    Section {
      placeholderRow(L10n.eidRequestWalletPairingMultipleDevicesCurrentDeviceButton)
    } header: {
      sectionHeader(L10n.eidRequestWalletPairingMultipleDevicesCurrentDeviceSectionTitle)
    }

    Section {
      placeholderRow(L10n.eidRequestWalletPairingMultipleDevicesOtherDevicesButton)
    } header: {
      sectionHeader(L10n.eidRequestWalletPairingMultipleDevicesOtherDevicesSectionTitle)
    }
  }

  private func placeholderRow(_ text: String) -> some View {
    Text(text)
      .font(.custom.body)
      .frame(maxWidth: .infinity, alignment: .leading)
      .redacted(reason: .placeholder)
      .padding(.vertical, .x2)
      .allowsHitTesting(false)
  }

  private func sectionCurrentDevice() -> some View {
    Section {
      VStack {
        switch viewModel.currentDevicePairingState {
        case .initial:
          if viewModel.isCurrentDevicePaired {
            pairingCurrentDeviceResultView(date: viewModel.currentDevicePairingDate)
              .transition(.opacity)
          } else {
            pairingCurrentDeviceButton()
              .transition(.opacity)
          }
        case .loading:
          pairingCurrentDeviceProgressView()
            .transition(.opacity)
        case .paired(let currentDevicePairingDate):
          pairingCurrentDeviceResultView(date: currentDevicePairingDate)
            .transition(.opacity)
        }
      }
      .padding(.vertical, .x2)
    } header: {
      sectionHeader(L10n.eidRequestWalletPairingMultipleDevicesCurrentDeviceSectionTitle)
    }
  }

  private func pairingCurrentDeviceButton() -> some View {
    Button {
      Task {
        await viewModel.pairDevice(.current)
      }
    } label: {
      Text(L10n.eidRequestWalletPairingMultipleDevicesCurrentDeviceButton)
        .foregroundStyle(ThemingAssets.Brand.Accent.link.swiftUIColor)
    }
  }

  private func pairingCurrentDeviceProgressView() -> some View {
    HStack {
      ProgressView()
        .controlSize(.mini)
        .accessibilityHidden(true)

      Text(L10n.eidRequestWalletPairingMultipleDevicesCurrentDeviceBody)
        .font(.custom.body)
        .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
    }
    .accessibilityElement(children: .combine)
  }

  private func pairingCurrentDeviceResultView(date: String?) -> some View {
    HStack {
      VStack(alignment: .leading) {
        Text(L10n.eidRequestWalletPairingCurrentDeviceCellTitle)
          .font(.custom.body)
        Text(viewModel.currentDevice)
          .font(.custom.footnote)
          .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
      }

      Spacer()

      HStack {
        if let date {
          Text(date)
            .font(.custom.body)
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
        }

        checkmark()
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(currentDeviceResultAccessibilityLabel(date: date))
  }

  private func currentDeviceResultAccessibilityLabel(date: String?) -> String {
    let title = L10n.eidRequestWalletPairingCurrentDeviceCellTitle

    guard let date else {
      return "\(title), \(viewModel.currentDevice)"
    }

    return L10n.eidRequestWalletPairingCurrentDeviceAlt(title, viewModel.currentDevice, date)
  }
}

#Preview {
  WalletPairingListView(caseId: "caseId")
}
