import BITCore
import BITL10n
import Foundation
import NavigatorUI
import SwiftUI

// MARK: - ErrorDataset

public struct ErrorDataset {

  // MARK: Lifecycle

  public init(_ contents: [InformationView2.ContentType], actions: [InformationView2.ActionType] = [], errorEvent: AppErrorEvent? = nil) {
    self.contents = contents
    if self.contents.containsHero() == false {
      self.contents = [.hero(image: ThemingAssets.closeCircle.swiftUIImage)] + self.contents
    }
    self.actions = actions
    error = errorEvent?.error()
  }

  @MainActor
  public init(_ errorEvent: AppErrorEvent, _ actions: [InformationView2.ActionType] = []) {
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

  var contents: [InformationView2.ContentType]
  let actions: [InformationView2.ActionType]
  var error: Error?
}

extension ErrorDataset {
  public static func governanceError(rawErrorCode: String, errorDescription: String) -> Self {
    ErrorDataset([
      .hero(image: ThemingAssets.shield.swiftUIImage),
      .title(L10n.tkErrorGovernanceErrorPrimary),
      .body(L10n.tkErrorGovernanceErrorSecondary),
      .caption(rawErrorCode),
      .caption(errorDescription),
    ])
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
      case .anyView,
           .hero,
           .spacer: nil
      }
    }
  }

  private var actionLabels: [String] {
    actions.compactMap { action in
      switch action {
      case .primary(let label, _, _, _, _),
           .primaryAsync(let label, _, _, _, _, _),
           .secondary(let label, _, _, _),
           .secondaryAsync(let label, _, _, _, _, _):
        label
      case .anyView:
        nil
      }
    }
  }
}
