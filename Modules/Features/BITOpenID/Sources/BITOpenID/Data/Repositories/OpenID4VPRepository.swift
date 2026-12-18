import BITCore
import BITCrypto
import BITJWT
import BITNetworking
import FactoryKit
import Foundation
import Moya

// MARK: - OpenID4VPRepository

struct OpenID4VPRepository: OpenID4VPRepositoryProtocol {

  // MARK: Internal

  func fetch(from url: URL) async throws -> AuthorizationRequestJWS {
    do {
      let data = try await networkService.request(PresentationEndpoint.authorizationRequest(url: url)).data
      return try await jwsDecoder.decodeVerified(AuthorizationRequestJWT.self, from: data)
    } catch let error as NetworkError where error.status == .gone {
      throw OpenID4VPRepositoryError.authorizationRequestExpired
    } catch let error as NetworkError where error.status == .notFound {
      throw OpenID4VPRepositoryError.authorizationRequestNotFound
    } catch let error as NetworkError where error.status == .noConnection {
      throw OpenID4VPRepositoryError.noConnection
    }
  }

  func submit(authorizationResponse: AuthorizationResponse, to url: URL, encryption: AuthorizationResponseEncryption) async throws -> PresentationResponse? {
    let data = try JSONSerialization.data(withJSONObject: authorizationResponse.asDictionary())
    let jwe = try jweEncrypter.encrypt(
      data: data,
      publicKey: encryption.jwk,
      encryptionAlgorithm: encryption.algorithm,
      compressionAlgorithm: nil)

    let response = try await networkService.request(PresentationEndpoint.submission(url: url, jwe: jwe))
    return try decodePresentationResponse(response)
  }

  func decline(url: URL, state: String?, with error: AuthorizationResponseErrorBody.Code) async throws -> PresentationResponse? {
    let body = AuthorizationResponseErrorBody(error: error, state: state)
    let response = try await networkService.request(PresentationEndpoint.errorSubmission(url: url, presentationErrorBody: body))
    return try decodePresentationResponse(response)
  }

  // MARK: Private

  @Injected(\NetworkContainer.service) private var networkService
  @Injected(\NetworkContainer.decoder) private var decoder
  @Injected(\.jwsDecoder) private var jwsDecoder
  @Injected(\.jweEncrypter) private var jweEncrypter

  private func decodePresentationResponse(_ response: Response) throws -> PresentationResponse? {
    guard response.statusCode == 200, !response.data.isEmpty else {
      return nil
    }

    do {
      return try decoder.decode(PresentationResponse.self, from: response.data)
    } catch let error as PresentationResponseValidationError {
      throw error
    } catch {
      return nil
    }
  }
}

// MARK: - OpenID4VPRepositoryError

public enum OpenID4VPRepositoryError: String, AppError {
  case noConnection = "PE200"
  case authorizationRequestExpired = "PE400"
  case authorizationRequestNotFound = "PE401"

  public var failureReason: String? {
    switch self {
    case .noConnection: "No internet connection when fetching authorization request"
    case .authorizationRequestExpired: "Presentation authorization request is expired"
    case .authorizationRequestNotFound: "Presentation authorization request was not found by verifier"
    }
  }
}
