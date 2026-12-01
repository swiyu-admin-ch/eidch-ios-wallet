import BITL10n
import SwiftUI

// MARK: - NotificationView

public struct NotificationView: View {

  // MARK: Lifecycle

  public init(icon: Image, iconWidth: CGFloat, title: String, content: String, notificationType: NotificationType = .default) {
    self.icon = icon
    self.iconWidth = iconWidth
    self.title = title
    self.content = content
    self.notificationType = notificationType
  }

  // MARK: Public

  public enum NotificationType {
    case `default`
    case dismiss(action: () -> Void)
    case primary(label: String, action: () -> Void, style: CustomButtonStyle)
    case complete(label: String, action: () -> Void, style: CustomButtonStyle, dismissAction: () -> Void)
  }

  public var body: some View {
    HStack(alignment: .top, spacing: .x4) {
      if !sizeCategory.isAccessibilityCategory {
        icon.accessibilityHidden(true)
      }

      switch notificationType {
      case .default: mainContent()
      case .dismiss(let action): dismissCellView(action: action)
      case .primary(let label, let action, let style): primaryCellView(label: label, action: action, buttonStyle: style)
      case .complete(let label, let action, let style, let dismissAction): completeCellView(primaryActionLabel: label, primaryAction: action, dismissAction: dismissAction, buttonStyle: style)
      }
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, .x3)
    .accessibilityElement(children: .combine)
    .accessibilityLabel("\(title). \(content)")
    .accessibilityNotificationActions(notificationType)
    .externalKeyboardDismissActions(dismissAction: dismissAction, separatorLeadingInset: separatorLeadingInset)
  }

  // MARK: Private

  @Environment(\.sizeCategory) private var sizeCategory

  private let icon: Image
  private let iconWidth: CGFloat
  private let title: String
  private let content: String
  private let notificationType: NotificationType

  private var dismissAction: (() -> Void)? {
    switch notificationType {
    case .complete(_, _, _, let dismissAction),
         .dismiss(let dismissAction):
      dismissAction
    case .default,
         .primary:
      nil
    }
  }

  private var separatorLeadingInset: CGFloat {
    guard !sizeCategory.isAccessibilityCategory else { return .x4 }
    return .x4 + iconWidth
  }

  private func mainContent() -> some View {
    VStack(alignment: .leading) {
      Text(title)
        .font(.custom.footnoteEmphasized)
        .foregroundColor(ThemingAssets.Label.primary.swiftUIColor)

      Text(content)
        .font(.custom.footnote)
        .foregroundColor(ThemingAssets.Label.secondary.swiftUIColor)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func primaryCellView(label: String, action: @escaping () -> Void, buttonStyle: CustomButtonStyle) -> some View {
    VStack(alignment: .leading) {
      mainContent()

      Button(label, action: {
        action()
      })
      .buttonStyle(buttonStyle)
      .controlSize(.regular)
      .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
  }

  @ViewBuilder
  private func dismissCellView(action: @escaping () -> Void) -> some View {
    mainContent()

    Button(action: {
      action()
    }, label: {
      Image(systemName: "xmark")
    })
    .buttonStyle(.borderless)
    .accessibilityHidden(true)
  }

  private func completeCellView(primaryActionLabel: String, primaryAction: @escaping () -> Void, dismissAction: @escaping () -> Void, buttonStyle: CustomButtonStyle) -> some View {
    HStack(alignment: .top, spacing: .x4) {
      primaryCellView(label: primaryActionLabel, action: primaryAction, buttonStyle: buttonStyle)

      Button(action: {
        dismissAction()
      }, label: {
        Image(systemName: "xmark")
      })
      .accessibilityHidden(true)
    }
  }
}

// MARK: - View + NotificationActions

extension View {
  fileprivate func accessibilityNotificationActions(_ notificationType: NotificationView.NotificationType) -> some View {
    modifier(AccessibilityActionsModifier(notificationType: notificationType))
  }
}

// MARK: - AccessibilityActionsModifier

fileprivate struct AccessibilityActionsModifier: ViewModifier {
  let notificationType: NotificationView.NotificationType

  func body(content: Content) -> some View {
    switch notificationType {
    case .default:
      content

    case .dismiss(let action):
      content
        .accessibilityAction(named: L10n.tkEidRequestNotificationCloseButton, action)

    case .primary(let label, let action, _):
      content
        .accessibilityAction(named: label, action)

    case .complete(let label, let action, _, let dismissAction):
      content
        .accessibilityActions {
          Button(label, action: action)
          Button(L10n.tkEidRequestNotificationCloseButton, action: dismissAction)
        }
    }
  }
}
