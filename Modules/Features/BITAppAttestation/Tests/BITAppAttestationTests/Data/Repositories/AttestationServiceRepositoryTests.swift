import BITNetworking
import FactoryKit
import Foundation
import Testing
@testable import BITAppAttestation
@testable import BITCrypto
@testable import BITJWT
@testable import BITLocalAuthentication
@testable import BITTestingCore
@testable import BITVault

@Suite(.serialized)
struct AttestationServiceRepositoryTests {

  // MARK: Lifecycle

  init() {
    Container.shared.reset()
    NetworkContainer.shared.reset()
    NetworkContainer.shared.stubClosure.register { { _ in .immediate } }

    let proofOfPossessionGenerator = ProofOfPossessionGeneratorProtocolSpy()
    let attestationChallengeRepository = AttestationChallengeRepositoryProtocolSpy()
    let didResolverSpy = DidResolverHelperProtocolSpy()

    proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReturnValue = mockClientAttestationProofOfPossession
    attestationChallengeRepository.fetchFromReturnValue = mockChallenge
    didResolverSpy.getDidFromReturnValue = clientAttestationSigningDidMock

    self.proofOfPossessionGenerator = proofOfPossessionGenerator
    self.attestationChallengeRepository = attestationChallengeRepository
    self.didResolverSpy = didResolverSpy

    Container.shared.attestationChallengeRepository.register { attestationChallengeRepository }
    Container.shared.proofOfPossessionGenerator.register { proofOfPossessionGenerator }
    Container.shared.didResolverHelper.register { didResolverSpy }

    repository = AttestationServiceRepository()
  }

  // MARK: Internal

  // MARK: - FetchChallenge

  @Test
  func fetchChallenge_success() async throws {
    let response = try await repository.fetchChallenge()

    #expect(response == mockChallenge)
    #expect(attestationChallengeRepository.fetchFromCallsCount == 1)
    #expect(attestationChallengeRepository.fetchFromReceivedEndpoint.map { URL(target: $0) } == URL(target: AttestationServiceEndpoint.challenge))
  }

  @Test
  func fetchChallenge_failure() async throws {
    attestationChallengeRepository.fetchFromThrowableError = NetworkError(status: .internalServerError)

    let error = await #expect(throws: NetworkError.self) {
      _ = try await repository.fetchChallenge()
    }

    #expect(error?.status == .internalServerError)
  }

  @Test
  func fetchChallenge_pinningFailure_propagatesPinningError() async throws {
    attestationChallengeRepository.fetchFromThrowableError = NetworkError(status: .pinning)

    let error = await #expect(throws: NetworkError.self) {
      _ = try await repository.fetchChallenge()
    }

    #expect(error?.status == .pinning)
  }

  @Test
  func fetchChallenge_timeout_throwsTimeout() async throws {
    attestationChallengeRepository.fetchFromThrowableError = NetworkError(status: .timeout)

    await #expect(throws: AttestationServiceRepositoryError.timeout) {
      _ = try await repository.fetchChallenge()
    }
  }

  @Test
  func fetchChallenge_teapot_throwsServiceDeactivated() async throws {
    attestationChallengeRepository.fetchFromThrowableError = NetworkError(status: .serviceDeactivated)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchChallenge()
    }
  }

  @Test
  func fetchChallenge_serviceUnavailable_throwsServiceDeactivated() async throws {
    attestationChallengeRepository.fetchFromThrowableError = NetworkError(status: .serviceUnavailable)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchChallenge()
    }
  }

  // MARK: - FetchClientAttestation

  @Test
  func fetchClientAttestation_success() async throws {
    let jwsDecoderMock = JWSDecoderMock(jwt: ClientAttestationJWT.Mock.sampleJWT, rawPayload: "rawPayload")
    Container.shared.jwsDecoder.register { jwsDecoderMock }

    let repository = AttestationServiceRepository()

    let expectedResponse = ClientAttestationJWT.Mock.sample
    mockResponse(code: 200, data: ClientAttestationResponse.Mock.sampleData)

    let response = try await repository.fetchClientAttestation(mockClientAttestationRequestBody)

    #expect(response.payload == expectedResponse.payload)
    #expect(jwsDecoderMock.decodeVerifiedCallsCount == 1)
    #expect(jwsDecoderMock.decodeCallsCount == 0)
  }

  @Test
  func fetchClientAttestation_signatureInvalid_throwsSignatureError() async throws {
    let jwsDecoderMock = JWSDecoderMock(
      jwt: ClientAttestationJWT.Mock.sampleJWT,
      rawPayload: "rawPayload",
      throwingError: JWSSignatureValidatorError.invalidSignature)
    Container.shared.jwsDecoder.register { jwsDecoderMock }

    let repository = AttestationServiceRepository()

    mockResponse(code: 200, data: ClientAttestationResponse.Mock.sampleData)

    await #expect(throws: JWSSignatureValidatorError.invalidSignature) {
      _ = try await repository.fetchClientAttestation(mockClientAttestationRequestBody)
    }
    #expect(jwsDecoderMock.decodeVerifiedCallsCount == 1)
  }

  @Test
  func fetchClientAttestation_failure() async throws {
    mockResponse(code: 500)

    let error = await #expect(throws: NetworkError.self) {
      _ = try await repository.fetchClientAttestation(mockClientAttestationRequestBody)
    }

    #expect(error?.status == .internalServerError)
  }

  @Test
  func fetchClientAttestation_timeout_throwsTimeout() async throws {
    mockResponse(code: 408)

    await #expect(throws: AttestationServiceRepositoryError.timeout) {
      _ = try await repository.fetchClientAttestation(mockClientAttestationRequestBody)
    }
  }

  @Test
  func fetchClientAttestation_teapot_throwsServiceDeactivated() async throws {
    mockResponse(code: 418)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchClientAttestation(mockClientAttestationRequestBody)
    }
  }

  @Test
  func fetchClientAttestation_serviceUnavailable_throwsServiceDeactivated() async throws {
    mockResponse(code: 503)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchClientAttestation(mockClientAttestationRequestBody)
    }
  }

  // MARK: - FetchKeyAttestation

  @Test
  func fetchKeyAttestation_success() async throws {
    let jwsDecoderMock = JWSDecoderMock(jwt: KeyAttestationJWT.Mock.sampleJWT, rawPayload: "rawPayload")
    Container.shared.jwsDecoder.register { jwsDecoderMock }

    let repository = AttestationServiceRepository()

    let expectedResponse = KeyAttestationJWT.Mock.sample
    mockResponse(code: 200, data: KeyAttestationResponse.Mock.sampleData)

    let response = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    let receivedArguments = proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments

    #expect(response.payload == expectedResponse.payload)
    #expect(receivedArguments?.body as? KeyAttestationRequestBody == mockKeyAttestationRequestBody)
    #expect(receivedArguments?.audience == clientAttestationSigningDidMock)
    #expect(receivedArguments?.challenge == mockChallenge)
    #expect(attestationChallengeRepository.fetchFromReceivedEndpoint.map { URL(target: $0) } == URL(target: AttestationServiceEndpoint.challenge))
    #expect(receivedArguments?.clientAttestation == mockClientAttestation)
    #expect(jwsDecoderMock.decodeVerifiedCallsCount == 1)
    #expect(jwsDecoderMock.decodeCallsCount == 0)
  }

  @Test
  func fetchKeyAttestation_fetchChallengeFails_throwsError() async throws {
    attestationChallengeRepository.fetchFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }

    #expect(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderCallsCount == 0)
  }

  @Test
  func fetchKeyAttestation_fetchChallengeTimeout_throwsTimeout() async throws {
    attestationChallengeRepository.fetchFromThrowableError = NetworkError(status: .timeout)

    await #expect(throws: AttestationServiceRepositoryError.timeout) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchKeyAttestation_generateProofOfPossessionFails_throwsError() async throws {
    proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchKeyAttestation_failure() async throws {
    mockResponse(code: 500)

    let error = await #expect(throws: NetworkError.self) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }

    #expect(error?.status == .internalServerError)
  }

  @Test
  func fetchKeyAttestation_unauthorized_deletesClientAttestation() async throws {
    let clientAttestationRepository = ClientAttestationRepositoryProtocolSpy()
    Container.shared.clientAttestationRepository.register { clientAttestationRepository }
    mockResponse(code: 401)

    let error = await #expect(throws: NetworkError.self) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }

    #expect(error?.status == .unauthorized)
    #expect(clientAttestationRepository.deleteCallsCount == 1)
  }

  @Test
  func fetchKeyAttestation_timeout_throwsTimeout() async throws {
    mockResponse(code: 408)

    await #expect(throws: AttestationServiceRepositoryError.timeout) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchKeyAttestation_teapot_throwsServiceDeactivated() async throws {
    mockResponse(code: 418)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchKeyAttestation_serviceUnavailable_throwsServiceDeactivated() async throws {
    mockResponse(code: 503)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchKeyAttestation(body: mockKeyAttestationRequestBody, clientAttestation: mockClientAttestation)
    }
  }

  // MARK: - FetchBatchKeyAttestation

  @Test
  func fetchBatchKeyAttestation_success() async throws {
    let jwsDecoderMock = JWSDecoderMock(jwt: KeyAttestationJWT.Mock.sampleJWT, rawPayload: "rawPayload")
    Container.shared.jwsDecoder.register { jwsDecoderMock }

    let repository = AttestationServiceRepository()

    try mockResponse(code: 200, data: BatchKeyAttestationResponse.Mock.data())

    let response = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody, mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    let receivedArguments = proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderReceivedArguments
    let requestBody = receivedArguments?.body as? BatchKeyAttestationRequestBody

    #expect(response.map(\.rawJWS) == ["key-attestation-1", "key-attestation-2"])
    #expect(requestBody?.keys.map(\.id) == [1, 2])
    #expect(receivedArguments?.audience == clientAttestationSigningDidMock)
    #expect(receivedArguments?.challenge == mockChallenge)
    #expect(attestationChallengeRepository.fetchFromReceivedEndpoint.map { URL(target: $0) } == URL(target: AttestationServiceEndpoint.challenge))
    #expect(receivedArguments?.clientAttestation == mockClientAttestation)
    #expect(jwsDecoderMock.decodeVerifiedCallsCount == 2)
    #expect(jwsDecoderMock.decodeCallsCount == 0)
  }

  @Test
  func fetchBatchKeyAttestation_unorderedResponse_returnsRequestOrder() async throws {
    let jwsDecoderMock = JWSDecoderMock(jwt: KeyAttestationJWT.Mock.sampleJWT, rawPayload: "rawPayload")
    Container.shared.jwsDecoder.register { jwsDecoderMock }

    let repository = AttestationServiceRepository()

    try mockResponse(code: 200, data: BatchKeyAttestationResponse.Mock.data(from: BatchKeyAttestationResponse.Mock.sampleUnordered))

    let response = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody, mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)

    #expect(response.map(\.rawJWS) == ["key-attestation-1", "key-attestation-2"])
  }

  @Test
  func fetchBatchKeyAttestation_emptyBody_returnsEmpty() async throws {
    let response = try await repository.fetchBatchKeyAttestation(body: [], clientAttestation: mockClientAttestation)

    #expect(response.isEmpty)
    #expect(!proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderCalled)
  }

  @Test
  func fetchBatchKeyAttestation_didResolverFails_throws() async throws {
    didResolverSpy.getDidFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchBatchKeyAttestation_fetchChallengeFails_throws() async throws {
    attestationChallengeRepository.fetchFromThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }

    #expect(proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderCallsCount == 0)
  }

  @Test
  func fetchBatchKeyAttestation_fetchChallengeTimeout_throwsTimeout() async throws {
    attestationChallengeRepository.fetchFromThrowableError = NetworkError(status: .timeout)

    await #expect(throws: AttestationServiceRepositoryError.timeout) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchBatchKeyAttestation_proofOfPossessionGenerationFails_throws() async throws {
    proofOfPossessionGenerator.callAsFunctionForAudienceChallengeClientAttestationEncoderThrowableError = TestingError.error

    await #expect(throws: TestingError.error) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchBatchKeyAttestation_failure() async throws {
    mockResponse(code: 500)

    let error = await #expect(throws: NetworkError.self) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }

    #expect(error?.status == .internalServerError)
  }

  @Test
  func fetchBatchKeyAttestation_timeout_throwsTimeout() async throws {
    mockResponse(code: 408)

    await #expect(throws: AttestationServiceRepositoryError.timeout) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchBatchKeyAttestation_teapot_throwsServiceDeactivated() async throws {
    mockResponse(code: 418)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchBatchKeyAttestation_serviceUnavailable_throwsServiceDeactivated() async throws {
    mockResponse(code: 503)

    await #expect(throws: AttestationServiceRepositoryError.serviceDeactivated) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }
  }

  @Test
  func fetchBatchKeyAttestation_keyAttestationCountNotMatching_throwsInvalidKeyAttestation() async throws {
    let jwsDecoderMock = JWSDecoderMock(jwt: KeyAttestationJWT.Mock.sampleJWT, rawPayload: "rawPayload", throwingError: nil)
    Container.shared.jwsDecoder.register { jwsDecoderMock }

    let repository = AttestationServiceRepository()

    try mockResponse(code: 200, data: BatchKeyAttestationResponse.Mock.data(from: BatchKeyAttestationResponse.Mock.sampleSingle))

    await #expect(throws: AttestationServiceRepositoryError.invalidKeyAttestation) {
      _ = try await repository.fetchBatchKeyAttestation(body: [mockKeyAttestationRequestBody, mockKeyAttestationRequestBody], clientAttestation: mockClientAttestation)
    }
  }

  // MARK: Private

  private let mockClientAttestation = ClientAttestationJWT.Mock.sample
  private let mockClientAttestationProofOfPossession = ClientAttestationProofOfPossession.Mock.sample
  private let mockClientAttestationRequestBody = ClientAttestationRequestBody.Mock.sample
  private let mockKeyAttestationRequestBody = KeyAttestationRequestBody.Mock.sample
  private let clientAttestationSigningDidMock = "did:tdw:example.com"
  private let mockChallenge = AttestationChallenge.Response.Mock.sample.challenge

  private let repository: AttestationServiceRepository
  private let proofOfPossessionGenerator: ProofOfPossessionGeneratorProtocolSpy
  private let attestationChallengeRepository: AttestationChallengeRepositoryProtocolSpy
  private let didResolverSpy: DidResolverHelperProtocolSpy

  private func mockResponse(code: Int, data: Data = Data()) {
    NetworkContainer.shared.endpointClosure.register {
      .networkResponse(code, data)
    }
  }
}
