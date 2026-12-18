import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITEntities

@MainActor
@Suite(.container)
struct MediaEntityTests {

  // MARK: Internal

  @Test(arguments: [
    (Data(), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"),
    (Data("abc".utf8), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"),
    (Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]), "4c4b6a3be1314ab86138bef4314dde022e600960d8689a2c8f8631802d20dab6"),
    (Data(#"{"a":1,"b":2}"#.utf8), "43258cff783fe7036d8a43033f830adfc60ec037382473548ac742b888292777"),
    (Data(#"{"b":2,"a":1}"#.utf8), "3fb75453225c732a76b7899ea2096dda1455189c89817239732182f73fe5a09f"),
  ])
  func init_keysRowBySha256OfData(data: Data, expectedHash: String) {
    let entity = MediaEntity(data: data, type: .image, mimeType: nil)

    #expect(entity.contentHash == expectedHash)
  }

  @Test
  func init_typeAndMimeTypeAreNotPartOfKey() {
    let image = MediaEntity(data: Self.data, type: .image, mimeType: "image/png")
    let schema = MediaEntity(data: Self.data, type: .jsonSchema, mimeType: nil)

    #expect(image.contentHash == schema.contentHash)
  }

  @Test
  func init_storesGivenValues() {
    let entity = MediaEntity(data: Self.data, type: .ocaBundle, mimeType: "application/json")

    #expect(entity.data == Self.data)
    #expect(entity.type == .ocaBundle)
    #expect(entity.mimeType == "application/json")
  }

  @Test
  func mediaType_persistsDatabaseSchemaNames() {
    #expect(MediaEntity.MediaType.allCases.map(\.rawValue) == [
      "ocaBundle",
      "issuerMetadata",
      "jsonSchema",
      "nonComplianceTrustListStatement",
      "requestObject",
      "identityTrustStatement",
      "credentialJson",
      "image",
    ])
  }

  @Test
  func isContentHashed() {
    let entity = MediaEntity(data: Self.data, type: .image, mimeType: nil)

    #expect(Container.shared.contentHasher().isContentHashed(entity))
  }

  @Test
  func mediaEntity_validData_returnsAnUnsavedRow() throws {
    let entity = try MediaEntity.validated(data: Self.data, type: .ocaBundle, mimeType: "application/json")

    #expect(entity.realm == nil)
    #expect(entity.contentHash == MediaEntity(data: Self.data, type: .ocaBundle, mimeType: nil).contentHash)
    #expect(entity.type == .ocaBundle)
  }

  @Test
  func mediaEntity_dataAtTheLimit_isAccepted() throws {
    let entity = try MediaEntity.validated(data: Data(count: RealmLimits.maximumBinarySize), type: .image, mimeType: nil)

    #expect(entity.data.count == RealmLimits.maximumBinarySize)
  }

  @Test
  func mediaEntity_dataOverTheLimit_throwsDataTooLarge() throws {
    let byteCount = RealmLimits.maximumBinarySize + 1

    #expect(throws: MediaEntityError.dataTooLarge(byteCount: byteCount)) {
      try MediaEntity.validated(data: Data(count: byteCount), type: .image, mimeType: nil)
    }
  }

  // MARK: Private

  private static let data = Data("media".utf8)

}
