import FactoryKit
import Foundation
import Testing
@testable import BITAppAttestation
@testable import BITCrypto
@testable import BITJsonCanonicalizer
@testable import BITJWT
@testable import BITNetworking
@testable import BITTestingCore
@testable import BITVault

@Suite(.container)
struct ProofOfPossessionGeneratorTests {

  // MARK: Lifecycle

  init() throws {
    let jwsEncoder = JWSEncoderMock<ClientAttestationProofOfPossessionJWT>()
    let jsonCanonicalizer = JsonCanonicalizerProtocolSpy()
    let appAttestationKeyRepository = AppAttestationKeyRepositoryProtocolSpy()

    jwsEncoder.encodeReturnValue = mockClientAttestationProofOfPossession
    jsonCanonicalizer.canonicalizeDataReturnValue = try JSONEncoder().encode(mockBody)
    appAttestationKeyRepository.getForReturnValue = mockSecKey

    self.jwsEncoder = jwsEncoder
    self.jsonCanonicalizer = jsonCanonicalizer
    self.appAttestationKeyRepository = appAttestationKeyRepository

    Container.shared.jwsEncoder.register { jwsEncoder }
    Container.shared.jsonCanonicalizer.register { jsonCanonicalizer }
    Container.shared.appAttestationKeyRepository.register { appAttestationKeyRepository }

    generator = ProofOfPossessionGenerator()
  }

  // MARK: Internal

  @Test
  func generate_assertParameters_success() throws {
    let pop = try generator(
      for: mockBody,
      audience: mockAudience,
      challenge: mockChallenge,
      clientAttestation: mockClientAttestation)

    #expect(pop == mockClientAttestationProofOfPossession)
    #expect(pop.payload.nonce == mockChallenge)
    #expect(pop.payload.audience == mockAudience)
    #expect(pop.payload.issuer == mockClientAttestation.payload.subject)

    #expect(appAttestationKeyRepository.getForReceivedType == .client)
    #expect(try jsonCanonicalizer.canonicalizeDataReceivedData == JSONEncoder().encode(mockBody))
  }

  @Test
  func generate_assertCount_success() throws {
    _ = try generator(
      for: mockBody,
      audience: mockAudience,
      challenge: mockChallenge,
      clientAttestation: mockClientAttestation)

    #expect(appAttestationKeyRepository.getForCallsCount == 1)
    #expect(jsonCanonicalizer.canonicalizeDataCallsCount == 1)
  }

  @Test
  func generate_getAttestationKeyFails_throwsError() throws {
    appAttestationKeyRepository.getForThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      _ = try generator(
        for: mockBody,
        audience: mockAudience,
        challenge: mockChallenge,
        clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func generate_jsonCanonicalizerFails_throwsError() throws {
    jsonCanonicalizer.canonicalizeDataThrowableError = TestingError.error

    #expect(throws: TestingError.error) {
      _ = try generator(
        for: mockBody,
        audience: mockAudience,
        challenge: mockChallenge,
        clientAttestation: mockClientAttestation)
    }
  }

  // MARK: Private

  private let mockBody = "mock_body"
  private let mockAudience = "did:tdw:example.com"
  private let mockClientAttestationProofOfPossession = ClientAttestationProofOfPossession.Mock.sample
  private let mockClientAttestation = ClientAttestationJWT.Mock.sample
  private let mockChallenge = AttestationChallenge.Response.Mock.sample.challenge
  private let mockSecKey = VaultKeyPair.Mock.ES256

  private let generator: ProofOfPossessionGenerator
  private let jwsEncoder: JWSEncoderMock<ClientAttestationProofOfPossessionJWT>
  private let jsonCanonicalizer: JsonCanonicalizerProtocolSpy
  private let appAttestationKeyRepository: AppAttestationKeyRepositoryProtocolSpy
}
