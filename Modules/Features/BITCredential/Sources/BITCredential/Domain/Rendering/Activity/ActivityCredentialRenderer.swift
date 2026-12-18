import BITActivity
import BITClaimsPathPointer
import BITCredentialShared
import BITEntities
import FactoryKit
import Foundation

// MARK: - ActivityCredentialRenderer

struct ActivityCredentialRenderer: ActivityCredentialRendererProtocol {

  // MARK: Internal

  func callAsFunction(batchItemId: UUID, claimPaths: [ClaimsPathPointer], status: CredentialStatus) async throws -> ActivityDetailCredential {
    let credential = try verifiableCredential(batchItemId: batchItemId, status: status)
    guard !claimPaths.isEmpty else {
      let rendered = await credentialRenderer.render(credential)
      return ActivityDetailCredential(
        id: rendered.id,
        displays: rendered.displays,
        environment: rendered.environment,
        clusters: [],
        statusListState: status,
        validFrom: credential.validFrom)
    }

    let rendered = try await credentialRenderer.renderWithClaims(credential)
    return ActivityDetailCredential(
      id: rendered.id,
      displays: rendered.displays,
      environment: rendered.environment,
      clusters: rendered.resolvedClusters.compactMap { $0.filtered(toPresentedPaths: claimPaths) },
      statusListState: status,
      validFrom: credential.validFrom)
  }

  // MARK: Private

  @Injected(\.dataStore) private var database
  @Injected(\.credentialRenderer) private var credentialRenderer

  private func verifiableCredential(batchItemId: UUID, status: CredentialStatus) throws -> VerifiableCredential {
    guard
      let item = try database.get(BatchItemEntity.self, forPrimaryKey: batchItemId),
      let batch = item.batch.first,
      let credential = batch.credential.first
    else {
      throw ActivityRenderingError.batchItemNotFound
    }
    return try VerifiableCredential(credential, batchItem: item, status: status)
  }
}
