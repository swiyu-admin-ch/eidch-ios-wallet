import Foundation
import RealmSwift

extension RealmMigrationService {

  // MARK: Internal

  func migrateToSchema39(_ migration: Migration) {
    let keptMediaHashes = batchMediaHashes(in: migration)
    let droppedMedia = deleteActivities(in: migration).merging(deletePresentations(in: migration)) { first, _ in first }
    deleteIssuances(in: migration)
    deleteAllImages(in: migration)
    for (contentHash, media) in droppedMedia {
      guard !keptMediaHashes.contains(contentHash) else { continue }
      migration.delete(media)
    }
  }

  // MARK: Private

  private func batchMediaHashes(in migration: Migration) -> Set<String> {
    var hashes = Set<String>()
    migration.enumerateObjects(ofType: "CredentialEntity") { _, newCredential in
      for batch in newCredential?.getChildren("batches") ?? [] {
        hashes.formUnion(batch.media.keys)
      }
    }
    return hashes
  }

  private func deletePresentations(in migration: Migration) -> [String: MigrationObject] {
    var media = [String: MigrationObject]()
    migration.enumerateObjects(ofType: "PresentationEntity") { _, newPresentation in
      guard let newPresentation else { return }
      media.merge(newPresentation.media) { first, _ in first }
      migration.delete(newPresentation)
    }
    return media
  }

  private func deleteIssuances(in migration: Migration) {
    migration.enumerateObjects(ofType: "IssuanceEntity") { _, newIssuance in
      guard let newIssuance else { return }
      migration.delete(newIssuance)
    }
  }

  private func deleteActivities(in migration: Migration) -> [String: MigrationObject] {
    var media = [String: MigrationObject]()
    migration.enumerateObjects(ofType: "CredentialActivityEntity") { _, newActivity in
      guard let newActivity else { return }
      media.merge(newActivity.media) { first, _ in first }
      migration.delete(newActivity)
    }
    return media
  }

  private func deleteAllImages(in migration: Migration) {
    migration.enumerateObjects(ofType: "ImageEntity") { _, newImage in
      guard let newImage else { return }
      migration.delete(newImage)
    }
  }
}

extension MigrationObject {
  fileprivate var media: [String: MigrationObject] {
    var media = [String: MigrationObject]()
    for object in getChildren("media") ?? [] {
      if let contentHash: String = object.getValue(forProperty: "contentHash") {
        media[contentHash] = object
      }
    }
    return media
  }
}
