import RealmSwift

extension OrphanCandidates {

  // MARK: Public

  /// Deletes every request object and compliance statement nothing links to any more, including ones an earlier write left behind.
  public static func deleteActivityMediaOrphans(in realm: Realm) {
    let orphans = realm.objects(MediaEntity.self)
      .where { $0.type == .authorizationRequest || $0.type == .nonComplianceTrustListStatement }
      .filter(\.isUnreferenced)
    realm.delete(Array(orphans))
  }

  /// Deletes the candidates nothing links to any more. To be called inside the write that releases them.
  public func deleteOrphans(in realm: Realm) {
    deleteUnreferencedImages(in: realm)
    deleteUnlinkedMedia(in: realm)
  }

  // MARK: Private

  private func deleteUnlinkedMedia(in realm: Realm) {
    let orphans = mediaHashes
      .compactMap { realm.object(ofType: MediaEntity.self, forPrimaryKey: $0) }
      .filter(\.isUnreferenced)
    realm.delete(orphans)
  }

  private func deleteUnreferencedImages(in realm: Realm) {
    let orphans = imageHashes
      .filter { realm.objects(CredentialActivityEntity.self).filter("ANY actorDisplays.imageHash == %@", $0).isEmpty }
      .compactMap { realm.object(ofType: ImageEntity.self, forPrimaryKey: $0) }
    realm.delete(orphans)
  }
}

// MARK: - MediaEntity

extension MediaEntity {
  var isUnreferenced: Bool {
    switch type {
    case .nonComplianceTrustListStatement:
      activities.isEmpty && presentations.isEmpty && !batches.contains(where: \.hasIssuance)
    default:
      batches.isEmpty && activities.isEmpty && presentations.isEmpty
    }
  }
}

// MARK: - BatchEntity

extension BatchEntity {
  fileprivate var hasIssuance: Bool {
    guard let realm else { return false }
    return !realm.objects(IssuanceEntity.self).filter("batch.id == %@", id).isEmpty
  }
}
