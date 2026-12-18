import BITCredentialShared
import BITOpenID
import Foundation
import Spyable

// MARK: - IssuerDisplayGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol IssuerDisplayGeneratorProtocol: Sendable {
  func callAsFunction(metadataDisplays: [CredentialIssuerMetadata.Display]?, entityNames: [String: String]?) -> [CredentialIssuerDisplay]
}

// MARK: - IssuerDisplayGenerator

struct IssuerDisplayGenerator: IssuerDisplayGeneratorProtocol {

  // MARK: Internal

  func callAsFunction(metadataDisplays: [CredentialIssuerMetadata.Display]?, entityNames: [String: String]?) -> [CredentialIssuerDisplay] {
    guard let entityNames else {
      return metadataDisplays?.map { display in
        CredentialIssuerDisplay(
          locale: display.locale,
          name: display.name,
          image: display.logo?.url?.dataURLData)
      } ?? []
    }

    let displays = metadataDisplays ?? []
    return entityNames.keys
      .sorted()
      .map { locale in
        CredentialIssuerDisplay(
          locale: locale,
          name: entityNames[locale],
          image: displayImage(for: locale, in: displays))
      }
  }

  // MARK: Private

  private func displayImage(for locale: String, in displays: [CredentialIssuerMetadata.Display]) -> Data? {
    if let exactMatch = displays.first(where: { $0.locale == locale }) {
      return exactMatch.logo?.url?.dataURLData
    }

    let prefixMatch = displays.first { display in
      guard let displayLocale = display.locale else { return false }
      // we cannot know if the entity name locale or metadata locale is more precise
      return displayLocale.hasPrefix(locale) || locale.hasPrefix(displayLocale)
    }
    if let prefixMatch {
      return prefixMatch.logo?.url?.dataURLData
    }

    let languageMatch = displays.first { display in
      guard let displayLocale = display.locale else { return false }
      return displayLocale.split(separator: "-").first == locale.split(separator: "-").first
    }
    return languageMatch?.logo?.url?.dataURLData
  }
}
