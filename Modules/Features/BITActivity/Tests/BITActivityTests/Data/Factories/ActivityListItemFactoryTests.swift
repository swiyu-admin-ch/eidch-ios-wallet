import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity

@Suite(.container)
struct ActivityListItemFactoryTests {

  // MARK: Lifecycle

  init() {
    Container.shared.preferredUserLanguageCodes.register { ["de"] }
    Container.shared.preferredUserLocales.register { ["de-CH"] }
  }

  // MARK: Internal

  @Test
  func callAsFunction_mapsTheRecordWithTheActorDisplayOfTheUserLanguage() {
    let record = ActivityRecord(id: UUID(), type: .presentationDeclined, createdAt: Date(), actor: .verifier(requestObject: nil))

    let item = factory(record, actorDisplays: [Self.englishDisplay, Self.germanDisplay])

    #expect(item == ActivityListItem(id: record.id, type: .presentationDeclined, createdAt: record.createdAt, actorDisplay: Self.germanDisplay))
  }

  @Test
  func callAsFunction_noUserLanguageMatch_usesTheDefaultDisplay() {
    let defaultDisplay = ActivityActorDisplay(name: "Default", locale: "")

    let item = factory(Self.record, actorDisplays: [Self.englishDisplay, defaultDisplay])

    #expect(item.actorDisplay == defaultDisplay)
  }

  @Test
  func callAsFunction_noActorDisplay_hasNoActor() {
    let item = factory(Self.record, actorDisplays: [])

    #expect(item.actorDisplay == nil)
  }

  // MARK: Private

  private static let record = ActivityRecord(id: UUID(), type: .issuance, createdAt: Date(), actor: .issuer(batchId: UUID()))
  private static let englishDisplay = ActivityActorDisplay(name: "English", locale: "en-CH")
  private static let germanDisplay = ActivityActorDisplay(name: "Deutsch", locale: "de-CH")

  private let factory = ActivityListItemFactory()
}
