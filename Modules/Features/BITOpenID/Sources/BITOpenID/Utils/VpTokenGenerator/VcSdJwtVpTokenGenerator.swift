import BITAnyCredentialFormat
import BITClaimsPathPointer
import BITCrypto
import BITJWT
import BITSdJWT
import BITVault
import FactoryKit
import Foundation

// MARK: - VcSdJwtVpTokenGenerator

struct VcSdJwtVpTokenGenerator: AnyVpTokenGeneratorProtocol {

  // MARK: Internal

  func generate(authorizationRequest: AuthorizationRequest, credential: any AnyCredential, keyPair: VaultKeyPair?, paths: [ClaimsPathPointer], withOrigin: String?) throws -> VpToken {
    guard let vcSdJWS = credential as? VcSdJWS else {
      throw AnyVpTokenGeneratorError.invalidFormat
    }
    let sdJwt = vcSdJWS.createSelectiveDisclosure(for: paths)

    guard let key = keyPair else { return sdJwt }
    let jws = try generateKeyBindingJWS(
      from: sdJwt,
      digestAlgorithm: vcSdJWS.digestAlgorithm,
      authorizationRequest: authorizationRequest,
      keyPair: key,
      withOrigin: withOrigin)
    return sdJwt + jws
  }

  // MARK: Private

  @Injected(\.sha256Hasher) private var sha256Hasher: Hashable
  @Injected(\.jwsEncoder) private var jwsEncoder: JWSEncoderProtocol

  private func generateKeyBindingJWS(
    from sdJwt: String,
    digestAlgorithm: SdJwtDigestAlgorithm,
    authorizationRequest: AuthorizationRequest,
    keyPair: VaultKeyPair,
    withOrigin: String?) throws
    -> String
  {
    let sdJwtData = Data(sdJwt.utf8)
    let sdHash = hash(data: sdJwtData, with: digestAlgorithm)

    // If the response mode is dc_api/dc_api.jwt and origin is set, use the origin as the audience as
    // specified in https://openid.net/specs/openid-4-verifiable-presentations-1_0.html#appendix-A.4-6.
    // else we fail.
    let isDcApiResponse = authorizationRequest.responseMode.isDigitalCredentialsApi

    if isDcApiResponse && withOrigin == nil {
      throw AnyVpTokenGeneratorError.missingDcApiOrigin
    }

    let aud = if let originAud = withOrigin, isDcApiResponse {
      "origin:\(originAud)"
    } else {
      authorizationRequest.clientIdentifier.raw
    }
    let jwt = KeyBindingJWT(sdHash: sdHash, audience: aud, nonce: authorizationRequest.nonce)
    let data = try jwsEncoder.encode(jwt, using: keyPair)
    return String(decoding: data, as: UTF8.self)
  }

  private func hash(data: Data, with algorithm: SdJwtDigestAlgorithm) -> String {
    switch algorithm {
    case .sha256:
      sha256Hasher.hash(data).base64URLEncodedString()
    }
  }
}
