import BITActivity
import BITCore
import BITCredentialShared
import BITEntities
import BITJWT
import BITOpenID
import FactoryKit
import Foundation

// MARK: - ActivityActorDisplayRenderer

struct ActivityActorDisplayRenderer: ActivityActorDisplayRendererProtocol {

  // MARK: Internal

  func issuerDisplays(batchId: UUID) async throws -> [ActivityActorDisplay] {
    let media = try batchMedia(batchId: batchId)
    return credentialRenderer.issuerDisplays(of: media).map { display in
      ActivityActorDisplay(name: display.name, locale: display.locale, image: display.image)
    }
  }

  func verifierDisplays(requestObject: Data) async throws -> [ActivityActorDisplay] {
    let request = try jwsDecoder.decode(AuthorizationRequestJWT.self, from: requestObject).payload
    return request.verifierDisplays.map { display in
      ActivityActorDisplay(name: display.name, locale: display.locale, image: display.logo)
    }
  }

  // MARK: Private

  @Injected(\.dataStore) private var database
  @Injected(\.jwsDecoder) private var jwsDecoder
  @Injected(\.credentialRenderer) private var credentialRenderer

  private func batchMedia(batchId: UUID) throws -> [CredentialMedia] {
    guard let batch = try database.get(BatchEntity.self, forPrimaryKey: batchId) else {
      throw ActivityRenderingError.batchNotFound
    }
    return batch.media.compactMap(CredentialMedia.init)
  }
}
