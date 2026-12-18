import BITActivity
import BITAnyCredentialFormat
import BITClaimsPathPointer
import BITCore
import BITEntities
import BITJWT
import BITOpenID
import FactoryKit
import Foundation

// MARK: - PresentedClaimsResolverError

enum PresentedClaimsResolverError: String, AppError {
  case batchItemNotFound = "PQ000"
  case noMatch = "PQ001"

  var failureReason: String? {
    switch self {
    case .batchItemNotFound: "Presented batch item was not found locally"
    case .noMatch: "Presented credential does not match the stored request"
    }
  }
}

// MARK: - PresentedClaimsResolver

struct PresentedClaimsResolver: PresentedClaimsResolverProtocol {

  // MARK: Internal

  func callAsFunction(requestObject: Data, batchItemId: UUID) async throws -> [ClaimsPathPointer] {
    let presentedItem = try presentedPayload(batchItemId: batchItemId)
    let request = try jwsDecoder.decode(AuthorizationRequestJWT.self, from: requestObject).payload
    guard let query = presentedQuery(in: request) else {
      throw PresentedClaimsResolverError.noMatch
    }
    let matches = try await payloadMatcher.matches(of: query.query, in: [presentedItem.payload: presentedItem.format])
    guard let match = matches.first else {
      throw PresentedClaimsResolverError.noMatch
    }
    return match.presentingPaths
  }

  // MARK: Private

  @Injected(\.dataStore) private var database
  @Injected(\.jwsDecoder) private var jwsDecoder
  @Injected(\.dcqlPayloadMatcher) private var payloadMatcher

  private func presentedQuery(in request: AuthorizationRequest) -> BITOpenID.DcqlQuery? {
    request.dcqlQuery ?? request.verificationQueryPublicStatements
      .first { request.scope == nil || $0.payload.request.scope == request.scope }?
      .payload.request.dcqlQuery
  }

  private func presentedPayload(batchItemId: UUID) throws -> (payload: String, format: CredentialFormat) {
    guard
      let item = try database.get(BatchItemEntity.self, forPrimaryKey: batchItemId),
      let batch = item.batch.first,
      let payload = item.payload.flatMap({ String(data: $0, encoding: .utf8) })
    else {
      throw PresentedClaimsResolverError.batchItemNotFound
    }
    return (payload, CredentialFormat(rawValue: batch.format.rawValue) ?? .vcSdJwt)
  }
}
