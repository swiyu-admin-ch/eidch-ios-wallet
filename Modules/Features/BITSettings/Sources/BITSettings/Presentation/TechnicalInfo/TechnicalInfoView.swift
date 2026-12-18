import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - TechnicalInfoView

struct TechnicalInfoView: View {

  // MARK: Internal

  var body: some View {
    List {
      Section(L10n.settingsTechnicalInfoAppSectionTitle) {
        KeyValueCell(key: L10n.settingsTechnicalInfoAppVersionTitle, value: viewModel.appVersion)
      }

      Section(L10n.settingsTechnicalInfoDeviceSectionTitle) {
        KeyValueCell(key: L10n.settingsTechnicalInfoModelTitle, value: viewModel.deviceModel)
        KeyValueCell(key: L10n.settingsTechnicalInfoOsTitle, value: viewModel.osVersion)
        KeyValueCell(key: L10n.settingsTechnicalInfoKeyStorageTitle, value: viewModel.hardwareKeyStorage)
        KeyValueCell(key: L10n.settingsTechnicalInfoNfcTitle, value: viewModel.nfc)
      }

      Section(L10n.settingsTechnicalInfoSettingsSectionTitle) {
        KeyValueCell(key: L10n.settingsTechnicalInfoDiagnosticDataTitle, value: viewModel.diagnosticData)
        KeyValueCell(key: L10n.settingsTechnicalInfoBiometricsTitle, value: viewModel.biometrics)
        KeyValueCell(key: L10n.settingsTechnicalInfoActivityListTitle, value: viewModel.activityList)
      }
    }
    .scrollContentBackground(.hidden)
    .background(ThemingAssets.Background.secondary.swiftUIColor)
    .navigationTitle(L10n.settingsTechnicalInfoTitle)
    .navigationBarTitleDisplayMode(.inline)
    .safeAreaInset(edge: .bottom) {
      ShareLink(
        item: PlainTextShareItem(text: viewModel.shareText, fileName: Self.shareFileName),
        preview: SharePreview(Self.shareFileName))
      {
        Label(L10n.settingsTechnicalInfoShareButton, systemImage: "square.and.arrow.up")
          .frame(maxWidth: .infinity)
      }
      .controlSize(.large)
      .buttonStyle(.primary)
      .padding(.x4)
    }
    .onAppear {
      viewModel.onAppear()
    }
  }

  // MARK: Private

  private static let shareFileName = "swiyu-technical-info.txt"

  @InjectedObservable(\.technicalInfoViewModel) private var viewModel: TechnicalInfoViewModel
}

#if DEBUG
#Preview {
  NavigationStack { TechnicalInfoView() }
}
#endif
