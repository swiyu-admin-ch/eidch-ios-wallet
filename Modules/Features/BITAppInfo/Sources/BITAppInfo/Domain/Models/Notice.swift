import Foundation

public struct Notice: Equatable, Hashable, Sendable, Identifiable {

  // MARK: Lifecycle

  init(
    id: String,
    sinceVersion: Version,
    icon: Data,
    iconDark: Data? = nil,
    title: String,
    body: String,
    detailTitle: String,
    detailBody: String,
    showIfNoEntry: Bool? = true)
  {
    self.id = id
    self.sinceVersion = sinceVersion
    self.icon = icon
    self.iconDark = iconDark
    self.title = title
    self.body = body
    self.detailTitle = detailTitle
    self.detailBody = detailBody
    self.showIfNoEntry = showIfNoEntry
  }

  // MARK: Public

  public let id: String

  // MARK: Internal

  let sinceVersion: Version
  let icon: Data
  let iconDark: Data?
  let title: String
  let body: String
  let detailTitle: String
  let detailBody: String
  let showIfNoEntry: Bool?

  /// Default visibility is normally true but for some cases where DB migrations are involved, it's false so that users don't
  /// see notice on fresh installs
  var defaultVisibility: Bool {
    showIfNoEntry ?? true
  }
}
