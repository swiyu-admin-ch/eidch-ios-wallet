import BITJWT
import BITNetworking
import BITSdJWT
import FactoryKit
import Foundation

// MARK: - TrustStatementRepository

struct TrustStatementRepository: TrustStatementRepositoryProtocol {

  // MARK: Internal

  func fetchProtectedIssuanceTrustListStatement(for subjectDid: String) async throws -> ProtectedIssuanceTrustListStatement {
    let url = try urlMapper.map(did: subjectDid)
    let response = try await networkService.request(TrustStatementEndpoint.protectedIssuanceTrustList(url: url))
    return try await jwsDecoder.decodeVerified(ProtectedIssuanceTrustListStatementJWT.self, from: response.data)
  }

  // MARK: Private

  @Injected(\NetworkContainer.service) private var networkService: NetworkService
  @Injected(\.jwsDecoder) private var jwsDecoder: JWSDecoderProtocol
  @Injected(\.trustRegistryUrlMapper) private var urlMapper
}
