import BITL10n
import SwiftUI

// MARK: - SettingsItem

public struct SettingsItem: View {

  // MARK: Lifecycle

  public init(image: Image, title: String, detail: String? = nil, type: SettingsItemType = .info, hasDivider: Bool = true) {
    self.init(icon: .image(image), title: title, detail: detail, type: type, hasDivider: hasDivider)
  }

  public init(icon: SettingsIcon = .none, title: String, detail: String? = nil, type: SettingsItemType = .info, hasDivider: Bool = true) {
    self.icon = icon
    self.title = title
    self.detail = detail
    self.type = type
    self.hasDivider = hasDivider
  }

  // MARK: Public

  public var body: some View {
    switch type {
    case .info:
      content
    case .link(let urlString):
      if let url = URL(string: urlString) {
        Link(destination: url, label: {
          content
        })
        .accessibilityHint(L10n.tkGlobalExternalLinkHint)
      }
    case .button(_, let action),
         .navigation(let action),
         .toggle(_, _, let action):
      Button(action: action) {
        content
      }
    }
  }

  // MARK: Private

  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.sizeCategory) private var sizeCategory
  @ScaledMetric(relativeTo: .body) private var trailingIconSize: CGFloat = 11
  @ScaledMetric(relativeTo: .body) private var leadingIconSize: CGFloat = 18

  private let icon: SettingsIcon
  private let title: String
  private let detail: String?
  private let type: SettingsItemType
  private let hasDivider: Bool

  private let itemMinHeight: CGFloat = 44

  private var foregroundColor: Color {
    if !isEnabled {
      ThemingAssets.Label.tertiary.swiftUIColor
    } else if case .button(let isDestructive, _) = type, isDestructive {
      ThemingAssets.Brand.Bright.swissRedLabel.swiftUIColor
    } else {
      ThemingAssets.Label.primary.swiftUIColor
    }
  }

  private var secondaryForegroundColor: Color {
    isEnabled ? ThemingAssets.Label.secondary.swiftUIColor : ThemingAssets.Label.tertiary.swiftUIColor
  }

  private var content: some View {
    VStack(spacing: 0) {
      HStack(spacing: 0) {
        leadingIcon()
          .accessibilityHidden(true)
        if sizeCategory.isAccessibilityCategory {
          verticalTexts()
        } else if case .toggle = type {
          verticalTexts()
        } else if case .navigation = type, detail != nil {
          verticalTexts()
        } else {
          horizontalTexts()
        }
        trailingView()
      }
      .accessibilityElement(children: .combine)
      .padding(.horizontal, .x6)
      .frame(minHeight: itemMinHeight, alignment: .center)
      if hasDivider {
        let leadingPadding: CGFloat = if case .none = icon { .x6 } else { leadingIconSize + .x12 }
        Divider()
          .padding(.leading, leadingPadding)
      }
    }
  }

  @ViewBuilder
  private func leadingIcon() -> some View {
    switch icon {
    case .image(let image):
      image
        .renderingMode(isEnabled ? nil : .template)
        .resizable()
        .scaledToFit()
        .foregroundStyle(foregroundColor)
        .frame(width: leadingIconSize, height: leadingIconSize)
        .padding(.trailing, .x6)
    case .empty:
      Color.clear
        .frame(width: leadingIconSize, height: leadingIconSize)
        .padding(.trailing, .x6)
    case .none:
      EmptyView()
    }
  }

  private func horizontalTexts() -> some View {
    HStack(spacing: 0) {
      Text(title)
        .multilineTextAlignment(.leading)
        .font(.custom.body)
        .foregroundColor(foregroundColor)
      Spacer(minLength: .x2)
      if let detail {
        let trailingPadding: CGFloat = if case .info = type { 0 } else { .x4 }
        Text(detail)
          .font(.custom.caption2)
          .foregroundColor(secondaryForegroundColor)
          .padding(.trailing, trailingPadding)
      }
    }
    .padding(.vertical, .x2)
  }

  @ViewBuilder
  private func verticalTexts() -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(title)
        .multilineTextAlignment(.leading)
        .font(.custom.body)
        .foregroundColor(foregroundColor)
      if let detail {
        Text(detail)
          .multilineTextAlignment(.leading)
          .font(.custom.caption1)
          .foregroundColor(secondaryForegroundColor)
      }
    }
    .padding(.vertical, .x2)
    Spacer()
  }

  @ViewBuilder
  private func trailingView() -> some View {
    switch type {
    case .button,
         .info:
      EmptyView()
    case .link:
      ThemingAssets.external.swiftUIImage
        .renderingMode(isEnabled ? nil : .template)
        .resizable()
        .scaledToFit()
        .frame(width: trailingIconSize, height: trailingIconSize)
        .foregroundColor(secondaryForegroundColor)
        .accessibilityHidden(true)
    case .navigation:
      ThemingAssets.chevronRight.swiftUIImage
        .resizable()
        .scaledToFit()
        .frame(width: trailingIconSize, height: trailingIconSize)
        .foregroundColor(secondaryForegroundColor)
        .accessibilityHidden(true)
    case .toggle(let isOn, let isLoading, _):
      Toggle("", isOn: isOn)
        .tint(ThemingAssets.Brand.Core.firGreen.swiftUIColor)
        .labelsHidden()
        .disabled(isLoading.wrappedValue)
        .allowsHitTesting(false)
    }
  }

}

// MARK: - SettingsIcon

public enum SettingsIcon {
  case none
  case empty
  case image(Image)
}

// MARK: - SettingsItemType

public enum SettingsItemType {
  case info
  case button(isDestructive: Bool = false, action: () -> Void)
  case navigation(action: () -> Void)
  case link(_ urlString: String)
  case toggle(isOn: Binding<Bool>, isLoading: Binding<Bool> = .constant(false), action: () -> Void)
}

#Preview {
  SettingsSection {
    VStack(spacing: 0) {
      SettingsItem(title: "Title", detail: "Detail")
      SettingsItem(title: "Title", detail: "Detail", type: .navigation {})
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Title", type: .button {})
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Title", type: .button(isDestructive: true) {})
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Title", type: .navigation {})
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Disabled", type: .navigation {})
        .disabled(true)
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Title", detail: "Detail", type: .navigation {})
      SettingsItem(icon: .empty, title: "Title", type: .navigation {})
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Title", type: .link("url"))
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Title", type: .toggle(isOn: .constant(true), isLoading: .constant(false), action: {}))
      SettingsItem(icon: .image(Image(systemName: "lock")), title: "Title", detail: "Detail", type: .toggle(isOn: .constant(true), isLoading: .constant(false), action: {}))
    }
  }
}
