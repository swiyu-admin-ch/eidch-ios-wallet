import BITCore
import BITDataStore
import BITEntities
import FactoryKit
import FactoryTesting
import Foundation
import RealmSwift
import Testing
@testable import BITMedia

@MainActor
@Suite(.container)
struct MediaRepositoryTests {

  // MARK: Lifecycle

  init() throws {
    Container.shared.configureInMemoryDataStore()
    realm = try Realm(configuration: Container.shared.realmDataStoreConfiguration())

    Container.shared.currentDate.register { Self.firstDate }
    repository = Container.shared.mediaRepository()
  }

  // MARK: Internal

  @Test
  func save_newData_storesRowKeyedBySha256() async throws {
    let hash = try await repository.save(Self.pngSignature, type: .image, mimeType: .png)

    let media = try await repository.get(hash: hash)
    #expect(hash == Self.pngSignatureHash)
    #expect(media == Media(
      hash: Self.pngSignatureHash,
      type: .image,
      mimeType: .png,
      data: Self.pngSignature,
      createdAt: Self.firstDate))
    #expect(storedRows().count == 1)
  }

  @Test
  func save_sameDataTwice_keepsFirstRowUntouched() async throws {
    let firstHash = try await repository.save(Self.json, type: .issuerMetadata, mimeType: nil)
    Container.shared.currentDate.register { Self.secondDate }

    let secondHash = try await repository.save(Self.json, type: .issuerMetadata, mimeType: .json)

    let media = try await repository.get(hash: firstHash)
    #expect(secondHash == firstHash)
    #expect(media.type == .issuerMetadata)
    #expect(media.mimeType == nil)
    #expect(media.createdAt == Self.firstDate)
    #expect(storedRows().count == 1)
  }

  @Test
  func save_sameDataUnderAnotherType_throwsAndKeepsFirstType() async throws {
    let hash = try await repository.save(Self.json, type: .jsonSchema, mimeType: nil)

    await #expect(throws: MediaRepositoryError.mediaTypeMismatch(stored: .jsonSchema, new: .ocaBundle)) {
      try await repository.save(Self.json, type: .ocaBundle, mimeType: nil)
    }

    let media = try await repository.get(hash: hash)
    #expect(media.type == .jsonSchema)
    #expect(storedRows().count == 1)
  }

  @Test
  func save_differentData_storesTwoRows() async throws {
    let firstHash = try await repository.save(Self.json, type: .ocaBundle, mimeType: nil)
    let secondHash = try await repository.save(Self.reorderedJson, type: .ocaBundle, mimeType: nil)

    #expect(firstHash != secondHash)
    #expect(storedRows().count == 2)
  }

  @Test
  func save_emptyData_storesRowKeyedByEmptyInputHash() async throws {
    let hash = try await repository.save(Data(), type: .credentialJson, mimeType: nil)

    #expect(hash == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
    #expect(try await repository.get(hash: hash).data == Data())
  }

  @Test
  func save_concurrentSameData_storesOneRow() async throws {
    let data = Self.json

    let hashes = try await withThrowingTaskGroup(of: String.self) { group in
      for _ in 0..<8 {
        group.addTask { try await repository.save(data, type: .issuerMetadata, mimeType: nil) }
      }
      var hashes = Set<String>()
      for try await hash in group {
        hashes.insert(hash)
      }
      return hashes
    }

    #expect(hashes.count == 1)
    #expect(storedRows().count == 1)
  }

  @Test
  func save_dataAtDatabaseLimit_stores() async throws {
    let data = Data(count: Self.databaseLimit)

    let hash = try await repository.save(data, type: .credentialJson, mimeType: nil)

    #expect(try await repository.get(hash: hash).data.count == Self.databaseLimit)
  }

  @Test
  func save_dataOverDatabaseLimit_throwsWithoutWriting() async throws {
    let data = Data(count: Self.databaseLimit + 1)

    await #expect(throws: MediaRepositoryError.dataTooLarge(byteCount: Self.databaseLimit + 1)) {
      try await repository.save(data, type: .credentialJson, mimeType: nil)
    }
    #expect(storedRows().isEmpty)
  }

  @Test
  func get_unknownHash_throwsNotFound() async throws {
    await #expect(throws: MediaRepositoryError.notFound) {
      try await repository.get(hash: Self.pngSignatureHash)
    }
  }

  @Test
  func get_uppercasedHash_throwsNotFound() async throws {
    let hash = try await repository.save(Self.pngSignature, type: .image, mimeType: nil)

    await #expect(throws: MediaRepositoryError.notFound) {
      try await repository.get(hash: hash.uppercased())
    }
  }

  @Test
  func exists_savedHash_returnsTrue() async throws {
    let hash = try await repository.save(Self.pngSignature, type: .image, mimeType: nil)

    #expect(try await repository.exists(hash: hash))
  }

  @Test
  func exists_unknownHash_returnsFalse() async throws {
    #expect(try await !repository.exists(hash: Self.pngSignatureHash))
  }

  @Test(arguments: [
    (MediaRepositoryError.notFound, "ME100"),
    (MediaRepositoryError.dataTooLarge(byteCount: 1), "ME400"),
    (MediaRepositoryError.mediaTypeMismatch(stored: .image, new: .ocaBundle), "ME401"),
  ])
  func error_hasCode(error: MediaRepositoryError, code: String) {
    #expect(error.code == code)
  }

  // MARK: Private

  private static let databaseLimit = 16_777_200
  private static let firstDate = Date(timeIntervalSince1970: 1_750_000_000)
  private static let secondDate = Date(timeIntervalSince1970: 1_760_000_000)
  private static let pngSignature = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
  private static let pngSignatureHash = "4c4b6a3be1314ab86138bef4314dde022e600960d8689a2c8f8631802d20dab6"
  private static let json = Data(#"{"a":1,"b":2}"#.utf8)
  private static let reorderedJson = Data(#"{"b":2,"a":1}"#.utf8)

  private let realm: Realm
  private let repository: MediaRepositoryProtocol

  private func storedRows() -> Results<MediaEntity> {
    realm.refresh()
    return realm.objects(MediaEntity.self)
  }

}
