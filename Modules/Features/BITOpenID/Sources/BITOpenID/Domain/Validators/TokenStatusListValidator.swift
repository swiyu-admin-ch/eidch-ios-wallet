import BITAnyCredentialFormat
import BITCrypto
import BITJWT
import BITSdJWT
import FactoryKit
import Foundation

// MARK: - TokenStatusListValidator

/// A structure representing a validator that checks the revocation and suspension status of a credential.
/// This structure is based on the Token Status List specification.
/// https://www.ietf.org/archive/id/draft-ietf-oauth-status-list-03.html
///
struct TokenStatusListValidator: AnyStatusCheckValidatorProtocol {

  // MARK: Internal

  func validate(_ anyStatus: any AnyStatus, issuer: String) async -> VcStatus {
    await validate(statuses: [anyStatus], issuer: issuer).first ?? .unknown
  }

  func validate(statuses: [any AnyStatus], issuer: String) async -> [VcStatus] {
    let tokenStatuses = statuses.map { $0 as? VcSdJwtTokenStatus }
    var statusLists = [String: JWS<TokenStatusList>]()
    for uri in Set(tokenStatuses.compactMap { $0?.statusList.uri }) {
      statusLists[uri] = await validatedStatusList(at: uri, issuer: issuer)
    }
    return tokenStatuses.map { status in
      guard
        let status,
        let statusJws = statusLists[status.statusList.uri],
        let statusCode = try? tokenStatusListDecoder.decode(statusJws, index: status.statusList.index)
      else { return .unknown }
      return statusCode.credentialStatus
    }
  }

  // MARK: Private

  @Injected(\.openID4VCIRepository) private var repository: OpenID4VCIRepositoryProtocol
  @Injected(\.tokenStatusListDecoder) private var tokenStatusListDecoder: TokenStatusListDecoderProtocol
  @Injected(\.jwsValidator) private var jwsValidator: JWSValidatorProtocol
  @Injected(\.didResolverHelper) private var didResolverHelper: DidResolverHelperProtocol
  @Injected(\.statusRegistryMapping) private var statusRegistryMapping: [String: String]

  private func validatedStatusList(at uri: String, issuer: String) async -> JWS<TokenStatusList>? {
    do {
      guard
        let statusUri = URL(string: uri),
        try isTrustedStatusListUri(statusUri, issuer: issuer),
        let statusJws = try? await repository.fetchCredentialStatus(from: statusUri),
        try await isValidStatusJws(statusJws, issuer: issuer, statusListUri: uri)
      else { return nil }
      return statusJws
    } catch {
      return nil
    }
  }

  private func isTrustedStatusListUri(_ url: URL, issuer: String) throws -> Bool {
    guard
      let statusListHost = url.host(),
      let issuerBaseRegistry = try didResolverHelper.getURL(from: issuer).host(),
      let trustedStatusListHost = statusRegistryMapping[issuerBaseRegistry]
    else {
      return false
    }
    return trustedStatusListHost == statusListHost
  }

  private func isValidStatusJws(_ jws: JWS<TokenStatusList>, issuer: String, statusListUri: String) async throws -> Bool {
    let did = try didResolverHelper.getDid(from: jws.header.keyIdentifier)
    guard
      jws.payload.subject == statusListUri,
      did == issuer
    else {
      return false
    }
    try jwsValidator.validateDate(jws)
    return true
  }
}

extension StatusCode {
  var credentialStatus: VcStatus {
    switch self {
    case 0: .valid
    case 1: .revoked
    case 2: .suspended
    default: .unsupported
    }
  }
}
