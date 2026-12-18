import BITCore
import FactoryKit
import Foundation

extension Array where Element: DisplayLocalizable {

  public func findActorDisplayWithFallback(
    preferredUserLocales: [UserLocale] = Container.shared.preferredUserLocales())
    -> Element?
  {
    let userLanguageCodes = preferredUserLocales.compactMap { $0.split(separator: "-").first.map(String.init) }
    let userLanguageMatch = userLanguageCodes
      .lazy
      .compactMap { code in first { $0.locale?.hasPrefix(code) == true } }
      .first

    return userLanguageMatch
      ?? first { $0.locale?.isEmpty == true }
      ?? findDisplayWithFallback()
  }
}
