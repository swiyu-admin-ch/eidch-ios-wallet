import BITL10n
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - ErrorView

public struct ErrorView: View {

  // MARK: Lifecycle

  /// - Parameter onClose: Called when the close button is tapped. Return `true` to let `ErrorView`
  ///   dismiss itself, or `false` when the closure takes care of the dismissal itself, for example
  ///   after performing an asynchronous operation.
  public init(dataset: ErrorDataset, onClose: (() -> Bool)? = nil) {
    self.dataset = dataset
    self.onClose = onClose
  }

  // MARK: Public

  public var body: some View {
    Group {
      // Without actions no `ButtonSheet` is rendered.
      if dataset.actions.isEmpty {
        InformationView(hero: { heroView }, content: { contentRows })
      } else {
        InformationView(hero: { heroView }, content: { contentRows }, actions: { actionRows })
      }
    }
    .navigationBarBackButtonHidden()
    .closeButtonToolbar {
      if onClose?() ?? true {
        navigator.dismiss()
      }
    }
  }

  // MARK: Private

  @Environment(\.navigator) private var navigator

  private let dataset: ErrorDataset
  private let onClose: (() -> Bool)?

  private var hero: Image? {
    for content in dataset.contents {
      if case .hero(let image) = content {
        return image
      }
    }
    return nil
  }

  private var contentViews: [ErrorContentView] {
    dataset.contents.filter { $0.isHero == false }.map(ErrorContentView.init)
  }

  @ViewBuilder
  private var heroView: some View {
    if let hero {
      InformationHero(image: hero)
    }
  }

  private var contentRows: some View {
    // Workaround for Apple feedback FB20692404 (https://developer.apple.com/forums/thread/802729): on iOS 26+
    // the async renderer can build `ForEach` rows off the main thread, where the Swift 6 isolation check of a
    // nonisolated; the rows are built on the main actor before it. Keep it until Apple ships a fix.
    let rows = contentViews.enumerated()
    return ForEach(Array(rows), id: \.offset) { @Sendable row in
      row.element
    }
  }

  private var actionRows: some View {
    // Same FB20692404 workaround as for the content rows.
    let rows = dataset.actions.map(ErrorActionView.init).enumerated()
    return ForEach(Array(rows), id: \.offset) { @Sendable row in
      row.element
    }
  }

}

// MARK: - ErrorContentView

private struct ErrorContentView: View {

  // MARK: Lifecycle

  init(_ content: ErrorDataset.Content) {
    self.content = content
  }

  // MARK: Internal

  var body: some View {
    switch content {
    case .hero:
      EmptyView()
    case .title(let label, let alt, let identifier):
      InformationTitle(label, alt: alt, identifier: identifier ?? InformationTitle.defaultIdentifier)
    case .body(let label, let alt, let identifier):
      InformationBody(label, alt: alt, identifier: identifier ?? InformationBody.defaultIdentifier)
    case .bodyBold(let label, let alt, let identifier):
      InformationBody(label, alt: alt, identifier: identifier ?? InformationBody.defaultIdentifier)
        .emphasized()
    case .caption(let label, let alt, let identifier):
      InformationCaption(label, alt: alt, identifier: identifier ?? InformationCaption.defaultIdentifier)
    case .captionErrorCode(let event):
      InformationCaption(event.displayCode)
    case .captionErrorDescription(let error, let alt, let identifier):
      InformationCaption("\(String(describing: error))\n\(error.localizedDescription)", alt: alt, identifier: identifier ?? InformationCaption.defaultIdentifier)
    case .captionButton(let label, let alt, let identifier, let action):
      InformationLink(label, alt: alt, identifier: identifier, action: action)
    }
  }

  // MARK: Private

  private let content: ErrorDataset.Content
}

// MARK: - ErrorActionView

private struct ErrorActionView: View {

  // MARK: Lifecycle

  init(_ action: ErrorDataset.Action) {
    self.action = action
  }

  // MARK: Internal

  @Environment(\.navigator) var navigator: Navigator

  var body: some View {
    switch action {
    case .primary(let label, let alt, let hint, let identifier, let action):
      InformationButton(label, alt: alt, hint: hint, identifier: identifier) { action(navigator) }
    case .secondary(let label, let alt, let identifier, let action):
      InformationButton(label, alt: alt, identifier: identifier ?? InformationButton.secondaryButton) { action(navigator) }
        .buttonStyle(.secondary)
    case .primaryAsync(let label, let alt, let identifier, let showsProgressView, let action):
      InformationButton(label, alt: alt, identifier: identifier, showsProgressView: showsProgressView) { await action(navigator) }
    case .secondaryAsync(let label, let alt, let identifier, let showsProgressView, let action):
      InformationButton(label, alt: alt, identifier: identifier ?? InformationButton.secondaryButton, showsProgressView: showsProgressView) { await action(navigator) }
        .buttonStyle(.secondary)
    }
  }

  // MARK: Private

  private let action: ErrorDataset.Action
}
