import SwiftUI

// MARK: - InformationView

public struct InformationView<Hero: View, Content: View, Actions: View>: View {

  // MARK: Lifecycle

  public init(
    @ViewBuilder hero: () -> Hero,
    @ViewBuilder content: () -> Content,
    @ViewBuilder actions: () -> Actions)
  {
    self.hero = hero()
    self.content = content()
    self.actions = actions()
    hasActions = true
  }

  // MARK: Public

  public var body: some View {
    AdaptiveColumnsView(
      primaryContent: { hero },
      secondaryContent: contentColumn,
      footer: { actionSheet().buttonStyle(.primary) })
      .navigationBar(.default, scrollEdgeAppearance: .default)
  }

  // MARK: Private

  private let hero: Hero
  private let content: Content
  private let actions: Actions
  private let hasActions: Bool

  private func contentColumn() -> some View {
    VStack(alignment: .leading, spacing: .x6) {
      content
    }
    .padding(.horizontal, .x6)
    .accessibilityElement(children: .contain)
    .frame(maxWidth: .infinity)
  }

  @ViewBuilder
  private func actionSheet() -> some View {
    if hasActions {
      if #available(iOS 18, *) {
        Group(subviews: actions) { subviews in
          if subviews.count > 1 {
            buttonSheet(subviews)
          } else {
            VStack(spacing: .x4) { subviews }
              .padding(.horizontal, .x6)
              .padding(.vertical, .x4)
          }
        }
      } else {
        buttonSheet(actions)
      }
    }
  }

  private func buttonSheet(_ content: some View) -> some View {
    ButtonSheet {
      VStack(spacing: .x4) {
        content
      }
    }
  }
}

extension InformationView where Actions == EmptyView {
  public init(
    @ViewBuilder hero: () -> Hero,
    @ViewBuilder content: () -> Content)
  {
    self.hero = hero()
    self.content = content()
    actions = EmptyView()
    hasActions = false
  }
}
