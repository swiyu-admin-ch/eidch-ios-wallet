import BITCore
import BITCrypto
import Foundation
import RealmSwift

// MARK: - Property

private enum Property: String {
  case actorDisplays
  case algorithm
  case authentication
  case batches
  case bindingType
  case bundleItems
  case contentHash
  case createdAt
  case credentialRendering
  case data
  case deferredCredential
  case deferredPollingInterval
  case dpopBinding
  case dpopKeyBinding
  case format
  case id
  case imageHash
  case issuer
  case issuerDid
  case items
  case keyBinding
  case keyBindings
  case keychainAlias
  case lastCredentialRequestAttemptAt
  case lastRefreshAttemptAt
  case media
  case mimeType
  case nextPresentableBundleItemId
  case payload
  case polledAt
  case pollingInterval
  case presentationCount
  case presented
  case progressState
  case progressionState
  case publicKey
  case rawCredentialData
  case rawOIDMetadata
  case rawOcaBundle
  case rawVcSchema
  case refreshedAt
  case state
  case status
  case statusListState
  case transactionId
  case type
  case validFrom
  case validUntil
  case verifiableCredential
}

extension RealmMigrationService {

  // MARK: Internal

  func statusListState(from status: String?) -> String {
    guard let status, Self.storedStatusListStates.contains(status) else { return "unknown" }
    return status
  }

  func migrateToSchema38(_ migration: Migration) {
    var mediaByHash = existingMedia(in: migration)
    var keyBindingsById = [String: MigrationObject]()

    migration.enumerateObjects(ofType: "CredentialEntity") { _, newCredential in
      guard let newCredential else { return }

      let media = convertMedia(of: newCredential, mediaByHash: &mediaByHash, in: migration)
      convertAuthentication(of: newCredential, keyBindingsById: &keyBindingsById, in: migration)

      if let verifiableCredential = newCredential.getObject(.verifiableCredential) {
        convertVerifiableCredential(
          verifiableCredential,
          of: newCredential,
          media: media,
          keyBindingsById: &keyBindingsById,
          in: migration)
      } else if let deferredCredential = newCredential.getObject(.deferredCredential) {
        convertDeferredCredential(
          deferredCredential,
          of: newCredential,
          media: media,
          keyBindingsById: &keyBindingsById,
          in: migration)
      }

      newCredential[.verifiableCredential] = nil
      newCredential[.deferredCredential] = nil
      newCredential[.rawCredentialData] = nil
      if newCredential.hasProperty(.credentialRendering) {
        newCredential[.credentialRendering] = nil
      }
    }

    let actorImageHashes = convertActivities(mediaByHash: &mediaByHash, in: migration)
    deleteCredentialStaging(in: migration)
    deleteImages(notIn: actorImageHashes, in: migration)
  }

  // MARK: Private

  private static let credentialStagingTypes = [
    "VerifiableCredentialEntity",
    "DeferredCredentialEntity",
    "BundleItemEntity",
    "BatchDataEntity",
    "CredentialKeyBindingEntity",
    "DPoPBindingEntity",
    "RawCredentialDataEntity",
    "CredentialRenderingEntity",
    "CredentialDisplayEntity",
    "CredentialIssuerDisplayEntity",
    "CredentialClaimClusterEntity",
    "CredentialClaimClusterDisplayEntity",
    "CredentialClaimEntity",
    "CredentialClaimDisplayEntity",
  ]

  private static let storedStatusListStates: Set<String> = ["valid", "suspended", "revoked"]
  private static let algorithms = ["ES256", "EdDSA"]
  private static let whitespace = Set(" \t\n\r".utf8)
  private static let base64URLCharacters = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".utf8)

  private func existingMedia(in migration: Migration) -> [String: MigrationObject] {
    var mediaByHash = [String: MigrationObject]()
    migration.enumerateObjects(ofType: "MediaEntity") { _, newMedia in
      guard let newMedia, let contentHash = newMedia[.contentHash] as? String else { return }
      mediaByHash[contentHash] = newMedia
    }
    return mediaByHash
  }

  private func convertMedia(of owner: MigrationObject, mediaByHash: inout [String: MigrationObject], in migration: Migration) -> [MigrationObject] {
    guard let rawCredentialData = owner.getObject(.rawCredentialData) else { return [] }

    let contents: [(data: Data?, type: String)] = [
      (decompressed(rawCredentialData[.rawOIDMetadata] as? Data), "issuerMetadata"),
      (decompressed(rawCredentialData[.rawOcaBundle] as? Data), "ocaBundle"),
      (decompressed(rawCredentialData[.rawVcSchema] as? Data), "jsonSchema"),
    ]

    var media = [MigrationObject]()
    for content in contents {
      guard let data = content.data, !data.isEmpty, data.count <= RealmLimits.maximumBinarySize else { continue }

      let contentHash = SHA256Hasher().hash(data).hexString
      if let existing = mediaByHash[contentHash] {
        media.append(existing)
        continue
      }

      let created = migration.create("MediaEntity", [
        .contentHash: contentHash,
        .type: content.type,
        .mimeType: mimeType(of: data, type: content.type),
        .data: data,
        .createdAt: Date(),
      ])
      mediaByHash[contentHash] = created
      media.append(created)
    }
    return media
  }

  private func decompressed(_ data: Data?) -> Data? {
    guard let data else { return nil }
    return (try? data.decompressed(ignoreHeaderBytes: false)) ?? data
  }

  private func mimeType(of data: Data, type: String) -> String {
    guard type == "issuerMetadata" else { return MimeType.json.rawValue }

    let content = data.drop { Self.whitespace.contains($0) }
    let isCompactJWS = content.count(where: { $0 == UInt8(ascii: ".") }) == 2
      && content.allSatisfy { $0 == UInt8(ascii: ".") || Self.base64URLCharacters.contains($0) }
    return isCompactJWS ? MimeType.jwt.rawValue : MimeType.json.rawValue
  }

  private func convertAuthentication(of newCredential: MigrationObject, keyBindingsById: inout [String: MigrationObject], in migration: Migration) {
    guard let authentication = newCredential.getObject(.authentication) else { return }

    authentication[.dpopKeyBinding] = keyBinding(
      from: authentication.getObject(.dpopBinding),
      keyBindingsById: &keyBindingsById,
      in: migration)
    authentication[.dpopBinding] = nil
  }

  private func convertVerifiableCredential(
    _ verifiableCredential: MigrationObject,
    of newCredential: MigrationObject,
    media: [MigrationObject],
    keyBindingsById: inout [String: MigrationObject],
    in migration: Migration)
  {
    let credentialCreatedAt = newCredential[.createdAt] as? Date ?? Date()
    let createdAt: Date = verifiableCredential.getValue(.refreshedAt) ?? credentialCreatedAt
    let isAccepted = verifiableCredential[.progressionState] as? String == "accepted"

    let batch = createBatch(
      of: newCredential,
      state: isAccepted ? "accepted" : "notYetAccepted",
      createdAt: createdAt,
      media: media,
      in: migration)
    batch[.validFrom] = verifiableCredential[.validFrom] as? Date
    batch[.validUntil] = verifiableCredential[.validUntil] as? Date

    let items = batch[.items] as? List<MigrationObject>
    for bundleItem in orderedBundleItems(of: verifiableCredential) {
      guard
        let id = bundleItem[.id] as? UUID,
        let payload = bundleItem[.payload] as? Data
      else { continue }

      let item = migration.create("BatchItemEntity", [
        .id: id,
        .payload: payload,
        .statusListState: statusListState(from: bundleItem[.status] as? String),
        .presentationCount: bundleItem[.presented] as? Bool == true ? 1 : 0,
        .createdAt: createdAt,
      ])
      item[.keyBinding] = keyBinding(
        from: bundleItem.getObject(.keyBinding),
        keyBindingsById: &keyBindingsById,
        in: migration)
      items?.append(item)
    }

    newCredential[.issuerDid] = verifiableCredential[.issuer] as? String
    newCredential[.lastCredentialRequestAttemptAt] = verifiableCredential[.lastRefreshAttemptAt] as? Date
    newCredential[.refreshedAt] = verifiableCredential[.refreshedAt] as? Date
  }

  private func convertDeferredCredential(
    _ deferredCredential: MigrationObject,
    of newCredential: MigrationObject,
    media: [MigrationObject],
    keyBindingsById: inout [String: MigrationObject],
    in migration: Migration)
  {
    let createdAt = deferredCredential[.createdAt] as? Date ?? newCredential[.createdAt] as? Date ?? Date()
    let progressState = deferredCredential[.progressState] as? String
    let isDenied = progressState == "invalid"

    let batch = createBatch(
      of: newCredential,
      state: progressState == "issuanceFailed" ? "issuanceFailed" : "notYetAccepted",
      createdAt: createdAt,
      media: media,
      in: migration)
    batch[.transactionId] = deferredCredential[.id] as? String
    batch[.deferredPollingInterval] = isDenied ? nil : deferredCredential[.pollingInterval] as? Int

    let items = batch[.items] as? List<MigrationObject>
    for legacyKeyBinding in deferredCredential.getChildren(.keyBindings) ?? [] {
      let item = migration.create("BatchItemEntity", [
        .id: UUID(),
        .statusListState: "unknown",
        .presentationCount: 0,
        .createdAt: createdAt,
      ])
      item[.keyBinding] = keyBinding(from: legacyKeyBinding, keyBindingsById: &keyBindingsById, in: migration)
      items?.append(item)
    }

    newCredential[.issuerDid] = nil
    newCredential[.lastCredentialRequestAttemptAt] = deferredCredential[.polledAt] as? Date
  }

  private func createBatch(
    of newCredential: MigrationObject,
    state: String,
    createdAt: Date,
    media: [MigrationObject],
    in migration: Migration)
    -> MigrationObject
  {
    let batch = migration.create("BatchEntity", [
      .id: UUID(),
      .format: batchFormat(of: newCredential),
      .state: state,
      .createdAt: createdAt,
    ])

    let batchMedia = batch[.media] as? List<MigrationObject>
    batchMedia?.append(objectsIn: media)

    let batches = newCredential[.batches] as? List<MigrationObject>
    batches?.append(batch)
    return batch
  }

  private func batchFormat(of newCredential: MigrationObject) -> String {
    let format: String? = newCredential.getValue(.format)
    return format == "dc+sd-jwt" ? "dc+sd-jwt" : "vc+sd-jwt"
  }

  private func orderedBundleItems(of verifiableCredential: MigrationObject) -> [MigrationObject] {
    let bundleItems = verifiableCredential.getChildren(.bundleItems) ?? []
    let nextPresentableBundleItemId = verifiableCredential[.nextPresentableBundleItemId] as? UUID

    guard
      let nextPresentableBundleItemId,
      let nextIndex = bundleItems.firstIndex(where: { $0[.id] as? UUID == nextPresentableBundleItemId })
    else {
      return bundleItems
    }

    var ordered = bundleItems
    ordered.insert(ordered.remove(at: nextIndex), at: 0)
    return ordered
  }

  private func keyBinding(
    from legacyKeyBinding: MigrationObject?,
    keyBindingsById: inout [String: MigrationObject],
    in migration: Migration)
    -> MigrationObject?
  {
    guard
      let legacyKeyBinding,
      let id = legacyKeyBinding[.id] as? UUID,
      let algorithm = algorithm(from: legacyKeyBinding[.algorithm] as? String)
    else {
      return nil
    }

    if let existing = keyBindingsById[id.uuidString] {
      return existing
    }

    let isHardware = legacyKeyBinding[.publicKey] as? Data == nil
    let keyBinding = migration.create("KeyBindingEntity", [
      .id: id,
      .algorithm: algorithm,
      .bindingType: isHardware ? "hardware" : "software",
      .keychainAlias: id.uuidString,
      .createdAt: Date(),
    ])
    keyBindingsById[id.uuidString] = keyBinding
    return keyBinding
  }

  private func algorithm(from value: String?) -> String? {
    Self.algorithms.first { $0.uppercased() == value?.uppercased() }
  }

  private func convertActivities(mediaByHash: inout [String: MigrationObject], in migration: Migration) -> Set<String> {
    var actorImageHashes = Set<String>()
    migration.enumerateObjects(ofType: "CredentialActivityEntity") { _, newActivity in
      guard let newActivity else { return }

      let media = convertMedia(of: newActivity, mediaByHash: &mediaByHash, in: migration)
      let activityMedia = newActivity[.media] as? List<MigrationObject>
      activityMedia?.append(objectsIn: media)
      newActivity[.rawCredentialData] = nil
      if newActivity.hasProperty(.credentialRendering) {
        newActivity[.credentialRendering] = nil
      }
      for actorDisplay in newActivity.getChildren(.actorDisplays) ?? [] {
        if let imageHash: String = actorDisplay.getValue(.imageHash) {
          actorImageHashes.insert(imageHash)
        }
      }
    }
    return actorImageHashes
  }

  private func deleteImages(notIn keptHashes: Set<String>, in migration: Migration) {
    migration.enumerateObjects(ofType: "ImageEntity") { _, newImage in
      guard let newImage else { return }

      let contentHash: String? = newImage.getValue(.contentHash)
      if !(contentHash.map(keptHashes.contains) ?? false) {
        migration.delete(newImage)
      }
    }
  }

  private func deleteCredentialStaging(in migration: Migration) {
    for type in Self.credentialStagingTypes {
      migration.enumerateObjects(ofType: type) { _, newObject in
        guard let newObject else { return }
        migration.delete(newObject)
      }
    }
  }
}

extension MigrationObject {

  fileprivate subscript(_ property: Property) -> Any? {
    get { self[property.rawValue] }
    set { self[property.rawValue] = newValue }
  }

  fileprivate func getObject(_ property: Property) -> MigrationObject? {
    getObject(forProperty: property.rawValue)
  }

  fileprivate func getChildren(_ property: Property) -> [MigrationObject]? {
    getChildren(property.rawValue)
  }

  fileprivate func getValue<T>(_ property: Property) -> T? {
    getValue(forProperty: property.rawValue)
  }

  fileprivate func hasProperty(_ property: Property) -> Bool {
    hasProperty(property.rawValue)
  }
}

extension Migration {

  fileprivate func create(_ type: String, _ values: [Property: Any]) -> MigrationObject {
    create(type, value: Dictionary(uniqueKeysWithValues: values.map { ($0.key.rawValue, $0.value) }))
  }
}
