import Foundation

// MARK: - OrphanCandidates

/// The content-hashed rows mutation may leave without an owner.
/// Captured before the write, because afterwards the entity no longer points at the rows it just released.
public struct OrphanCandidates {

  // MARK: Lifecycle

  public init(_ credential: CredentialEntity) {
    let activities = Array(credential.activities)

    imageHashes = activities.actorImages()
    mediaHashes = Set(credential.batches.flatMap { $0.media.map(\.contentHash) })
      .union(activities.flatMap { $0.media.map(\.contentHash) })
      .union(credential.presentations.flatMap { $0.media.map(\.contentHash) })
  }

  public init(_ activity: CredentialActivityEntity) {
    imageHashes = activity.actorImages
    mediaHashes = Set(activity.media.map(\.contentHash))
  }

  public init(_ presentation: PresentationEntity) {
    imageHashes = []
    mediaHashes = Set(presentation.media.map(\.contentHash))
  }

  public init(_ issuance: IssuanceEntity) {
    imageHashes = []
    mediaHashes = Set(issuance.batch?.media.filter { $0.type == .nonComplianceTrustListStatement }.map(\.contentHash) ?? [])
  }

  // MARK: Internal

  let imageHashes: Set<String>
  let mediaHashes: Set<String>

  var isEmpty: Bool {
    imageHashes.isEmpty && mediaHashes.isEmpty
  }
}
