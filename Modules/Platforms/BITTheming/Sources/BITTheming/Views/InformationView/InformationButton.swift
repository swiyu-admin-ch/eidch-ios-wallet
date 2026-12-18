import SwiftUI

// MARK: - InformationButton

public struct InformationButton: View {

  // MARK: Lifecycle

  public init(
    _ label: String,
    alt: String? = nil,
    hint: String? = nil,
    identifier: String? = nil,
    action: @escaping () -> Void)
  {
    self.label = label
    self.alt = alt
    self.hint = hint
    self.identifier = identifier ?? Self.primaryButton
    self.action = .sync(action)
  }

  public init(
    _ label: String,
    alt: String? = nil,
    hint: String? = nil,
    identifier: String? = nil,
    showsProgressView: Bool = true,
    action: @escaping () async -> Void)
  {
    self.label = label
    self.alt = alt
    self.hint = hint
    self.identifier = identifier ?? Self.primaryButton
    self.action = .async(action, showsProgressView: showsProgressView)
  }

  // MARK: Public

  public static let primaryButton = "primaryButton"
  public static let secondaryButton = "secondaryButton"

  public var body: some View {
    button
      .controlSize(.large)
      .accessibilityLabel(alt ?? label)
      .if(let: hint) { value, view in
        view.accessibilityHint(value)
      }
      .accessibilityIdentifier(identifier)
  }

  // MARK: Private

  private enum Action {
    case sync(() -> Void)
    case async(() async -> Void, showsProgressView: Bool)
  }

  private let label: String
  private let alt: String?
  private let hint: String?
  private let identifier: String
  private let action: Action

  @ViewBuilder private var button: some View {
    switch action {
    case .sync(let action):
      Button(action: action) { title }
    case .async(let action, let showsProgressView):
      AsyncButton(action: action, showsProgressView: showsProgressView) { title }
    }
  }

  private var title: some View {
    Text(label)
      .multilineTextAlignment(.leading)
      .frame(maxWidth: .infinity)
  }
}
