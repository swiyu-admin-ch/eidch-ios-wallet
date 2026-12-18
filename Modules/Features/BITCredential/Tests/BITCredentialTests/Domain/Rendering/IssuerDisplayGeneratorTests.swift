import Foundation
import Testing
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID

struct IssuerDisplayGeneratorTests {

  // MARK: Internal

  @Test
  func callAsFunction_entityNames_nameEachLocaleWithItsMetadataLogo() {
    let displays = makeMetadataDisplays(locales: ["de-CH", "en-US"])

    let issuerDisplays = IssuerDisplayGenerator()(
      metadataDisplays: displays,
      entityNames: ["de-CH": "de-CH entityName", "en-US": "en-US entityName"])

    #expect(issuerDisplays.map(\.locale) == ["de-CH", "en-US"])
    #expect(issuerDisplays.map(\.name) == ["de-CH entityName", "en-US entityName"])
    #expect(issuerDisplays.map(\.image) == displays.map { $0.logo?.url?.dataURLData })
  }

  @Test
  func callAsFunction_entityNameLocales_matchTheMetadataLogoByPrefix() {
    let displays = makeMetadataDisplays(locales: ["de-CH", "en-US", "fr", "es"])

    let issuerDisplays = IssuerDisplayGenerator()(
      metadataDisplays: displays,
      entityNames: ["de-CH": "de", "en": "en", "fr-CH": "fr", "rm": "rm"])

    #expect(issuerDisplays.map(\.locale) == ["de-CH", "en", "fr-CH", "rm"])
    #expect(issuerDisplays[0].image == displays[0].logo?.url?.dataURLData)
    #expect(issuerDisplays[1].image == displays[1].logo?.url?.dataURLData)
    #expect(issuerDisplays[2].image == displays[2].logo?.url?.dataURLData)
    #expect(issuerDisplays[3].image == nil)
  }

  @Test
  func callAsFunction_sameLanguageDifferentRegion_matchTheMetadataLogoByLanguage() {
    let displays = makeMetadataDisplays(locales: ["de-CH", "en-GB"])

    let issuerDisplays = IssuerDisplayGenerator()(metadataDisplays: displays, entityNames: ["en-CH": "en"])

    #expect(issuerDisplays.map(\.locale) == ["en-CH"])
    #expect(issuerDisplays[0].image == displays[1].logo?.url?.dataURLData)
  }

  @Test
  func callAsFunction_noEntityNames_returnsTheMetadataDisplays() {
    let displays = makeMetadataDisplays(locales: ["de-CH", "en-US"])

    let issuerDisplays = IssuerDisplayGenerator()(metadataDisplays: displays, entityNames: nil)

    #expect(issuerDisplays.map(\.locale) == ["de-CH", "en-US"])
    #expect(issuerDisplays.map(\.name) == ["issuer de-CH", "issuer en-US"])
    #expect(issuerDisplays.map(\.image) == displays.map { $0.logo?.url?.dataURLData })
  }

  // MARK: Private

  private func makeMetadataDisplays(locales: [String]) -> [CredentialIssuerMetadata.Display] {
    locales.map {
      let base64 = Data($0.utf8).base64EncodedString()
      return CredentialIssuerMetadata.Display(
        name: "issuer \($0)",
        locale: $0,
        logo: CredentialIssuerMetadata.Logo(url: URL(string: "data:image/png;base64,\(base64)")))
    }
  }
}
