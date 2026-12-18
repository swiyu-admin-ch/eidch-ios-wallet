import RealmSwift

extension CredentialEntity {
  public var presentations: [PresentationEntity] {
    guard let realm else { return [] }

    let itemIds = Array(batches.flatMap { $0.items.map(\.id) })
    return Array(realm.objects(PresentationEntity.self).filter("ANY batchItems.batchItem.id IN %@", itemIds))
  }
}
