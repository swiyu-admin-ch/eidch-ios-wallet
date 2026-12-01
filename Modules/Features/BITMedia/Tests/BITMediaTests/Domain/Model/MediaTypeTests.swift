import BITEntities
import Testing
@testable import BITMedia

struct MediaTypeTests {

  @Test(arguments: MediaType.allCases)
  func entityType_roundTrips(type: MediaType) {
    #expect(MediaType(type.entityType) == type)
  }

  @Test(arguments: MediaType.allCases)
  func entityType_keepsRawValue(type: MediaType) {
    #expect(type.entityType.rawValue == type.rawValue)
  }

  @Test
  func allCases_coverEveryEntityType() {
    #expect(Set(MediaType.allCases.map(\.entityType)) == Set(MediaEntity.MediaType.allCases))
  }

}
