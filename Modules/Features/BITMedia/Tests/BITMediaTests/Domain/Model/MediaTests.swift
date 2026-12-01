import BITCore
import BITEntities
import Foundation
import Testing
@testable import BITMedia

struct MediaTests {

  @Test(arguments: MimeType.allCases)
  func init_knownMimeType_mapsToCase(mimeType: MimeType) {
    let entity = MediaEntity(data: Data(), type: .image, mimeType: mimeType.rawValue)

    #expect(Media(entity).mimeType == mimeType)
  }

  @Test
  func init_unknownMimeType_mapsToNil() {
    let entity = MediaEntity(data: Data(), type: .image, mimeType: "image/svg+xml")

    #expect(Media(entity).mimeType == nil)
  }

  @Test
  func init_noMimeType_mapsToNil() {
    let entity = MediaEntity(data: Data(), type: .image, mimeType: nil)

    #expect(Media(entity).mimeType == nil)
  }

}
