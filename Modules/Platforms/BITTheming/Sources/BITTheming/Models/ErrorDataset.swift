import BITCore
import BITL10n
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - ErrorDataset

public struct ErrorDataset {

  // MARK: Lifecycle

  public init(_ contents: [Content], actions: [Action] = [], errorEvent: AppErrorEvent? = nil) {
    self.contents = contents
    if self.contents.contains(where: \.isHero) == false {
      self.contents = [.hero(ThemingAssets.closeCircle.swiftUIImage)] + self.contents
    }
    self.actions = actions
    error = errorEvent?.error()
  }

  @MainActor
  public init(_ errorEvent: AppErrorEvent, _ actions: [Action] = []) {
    let error = errorEvent.error()
    self.init([
      .title(L10n.tkErrorGenericPrimary),
      .body(L10n.tkErrorGenericSecondary),
      .captionButton(L10n.tkErrorGenericHelpLinkLabel) {
        guard let url = URL(string: L10n.tkErrorGenericHelpLinkValue) else { return }
        UIApplication.shared.open(url)
      },
      .captionErrorCode(errorEvent),
      .captionErrorDescription(error),
    ], actions: actions)
    self.error = error
  }

  // MARK: Public

  public func appendingErrorCode(_ errorCode: String?) -> Self {
    guard let errorCode else { return self }
    return Self(contents + [.caption(errorCode)], actions: actions)
  }

  // MARK: Internal

  var contents: [Content]
  let actions: [Action]
  var error: Error?
}

extension ErrorDataset {

  // MARK: - Content

  public enum Content {
    case hero(Image)
    case title(_ label: String, alt: String? = nil, identifier: String? = nil)
    case body(_ label: String, alt: String? = nil, identifier: String? = nil)
    case bodyBold(_ label: String, alt: String? = nil, identifier: String? = nil)
    case caption(_ label: String, alt: String? = nil, identifier: String? = nil)
    case captionErrorCode(_ error: AppErrorEvent)
    case captionErrorDescription(_ error: Error, alt: String? = nil, identifier: String? = nil)
    case captionButton(_ label: String, alt: String? = nil, identifier: String? = nil, () -> Void)

    // MARK: Internal

    var isHero: Bool {
      if case .hero = self {
        return true
      }
      return false
    }

  }

  // MARK: - Action

  public enum Action {
    case primary(_ label: String, alt: String? = nil, hint: String? = nil, identifier: String? = nil, NavigatorAction)
    case secondary(_ label: String, alt: String? = nil, identifier: String? = nil, NavigatorAction)
    case primaryAsync(_ label: String, alt: String? = nil, identifier: String? = nil, showsProgressView: Bool = true, AsyncNavigatorAction)
    case secondaryAsync(_ label: String, alt: String? = nil, identifier: String? = nil, showsProgressView: Bool = true, AsyncNavigatorAction)
  }
}

extension ErrorDataset {
  public static func governanceError(rawErrorCode: String, errorDescription: String, errorEvent: AppErrorEvent? = nil) -> Self {
    ErrorDataset([
      .hero(ThemingAssets.shield.swiftUIImage),
      .title(L10n.tkErrorGovernanceErrorPrimary),
      .body(L10n.tkErrorGovernanceErrorSecondary),
      .caption(rawErrorCode),
      .caption(errorDescription),
    ], errorEvent: errorEvent)
  }
}

// MARK: Hashable

extension ErrorDataset: Hashable {

  // MARK: Public

  public static func == (lhs: ErrorDataset, rhs: ErrorDataset) -> Bool {
    lhs.contentLabels == rhs.contentLabels && lhs.actionLabels == rhs.actionLabels
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(contentLabels)
    hasher.combine(actionLabels)
  }

  // MARK: Private

  private var contentLabels: [String] {
    contents.compactMap { content in
      switch content {
      case .body(let label, _, _):
        label
      case .bodyBold(let label, _, _):
        label
      case .caption(let label, _, _):
        label
      case .captionButton(let label, _, _, _):
        label
      case .title(let label, _, _):
        label
      case .captionErrorCode(let error):
        error.displayCode
      case .captionErrorDescription(let error, _, _):
        "\(String(describing: error))\n\(error.localizedDescription)"
      case .hero: nil
      }
    }
  }

  private var actionLabels: [String] {
    actions.compactMap { action in
      switch action {
      case .primary(let label, _, _, _, _),
           .primaryAsync(let label, _, _, _, _),
           .secondary(let label, _, _, _),
           .secondaryAsync(let label, _, _, _, _):
        label
      }
    }
  }
}
