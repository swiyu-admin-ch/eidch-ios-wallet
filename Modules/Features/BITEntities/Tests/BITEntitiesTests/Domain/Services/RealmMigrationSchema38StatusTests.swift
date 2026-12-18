import Testing
@testable import BITEntities

@Suite("Schema 38 status list state")
struct RealmMigrationSchema38StatusTests {

  @Test(arguments: ["valid", "suspended", "revoked"])
  func statusListResult_isKept(status: String) {
    #expect(RealmMigrationService().statusListState(from: status) == status)
  }

  @Test(arguments: ["expired", "businessExpired", "notYetValid", "unsupported", "unknown"])
  func derivedOrUnresolvedStatus_becomesUnknown(status: String) {
    #expect(RealmMigrationService().statusListState(from: status) == "unknown")
  }

  @Test
  func missingStatus_becomesUnknown() {
    #expect(RealmMigrationService().statusListState(from: nil) == "unknown")
  }
}
