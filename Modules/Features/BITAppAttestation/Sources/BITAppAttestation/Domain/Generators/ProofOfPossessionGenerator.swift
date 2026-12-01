import BITCrypto
import BITJsonCanonicalizer
import BITJWT
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - ProofOfPossessionGeneratorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ProofOfPossessionGeneratorProtocol: Sendable {
  func callAsFunction(
    for body: Encodable,
    audience: String?,
    challenge: AttestationChallenge,
    clientAttestation: ClientAttestation,
    encoder: JSONEncoder) throws
    -> ClientAttestationProofOfPossession
}

extension ProofOfPossessionGeneratorProtocol {
  public func callAsFunction(
    for body: Encodable,
    audience: String? = nil,
    challenge: AttestationChallenge,
    clientAttestation: ClientAttestation,
    encoder: JSONEncoder = JSONEncoder()) throws
    -> ClientAttestationProofOfPossession
  {
    try callAsFunction(for: body, audience: audience, challenge: challenge, clientAttestation: clientAttestation, encoder: encoder)
  }
}

// MARK: - ProofOfPossessionGenerator

struct ProofOfPossessionGenerator: ProofOfPossessionGeneratorProtocol {

  // MARK: Internal

  func callAsFunction(
    for body: Encodable,
    audience: String?,
    challenge: AttestationChallenge,
    clientAttestation: ClientAttestation,
    encoder: JSONEncoder) throws
    -> ClientAttestationProofOfPossession
  {
    let clientAttestationKey = try appAttestationKeyRepository.get(for: .client)

    let canonicalizedBody = try jsonCanonicalizer.canonicalize(data: encoder.encode(body))
    let bodyHash = sha256Hasher.hash(canonicalizedBody).hexString

    let jwt = ClientAttestationProofOfPossessionJWT(
      expiredAt: Date().addingTimeInterval(300), // Must be current time + 5 min (cf. specifications)
      issuer: clientAttestation.payload.subject,
      jwtId: UUID().uuidString,
      audience: audience,
      requestBody: bodyHash,
      nonce: challenge,
      issuedAt: Date())

    return try jwsEncoder.encode(jwt, keyPair: clientAttestationKey)
  }

  // MARK: Private

  @Injected(\.sha256Hasher) private var sha256Hasher: Hashable
  @Injected(\.jwsEncoder) private var jwsEncoder: JWSEncoderProtocol
  @Injected(\.jsonCanonicalizer) private var jsonCanonicalizer: JsonCanonicalizerProtocol
  @Injected(\.appAttestationKeyRepository) private var appAttestationKeyRepository: AppAttestationKeyRepositoryProtocol

}
