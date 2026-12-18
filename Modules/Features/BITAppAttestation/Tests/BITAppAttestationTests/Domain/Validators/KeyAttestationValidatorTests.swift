// swiftlint: disable implicitly_unwrapped_optional force_unwrapping
import FactoryKit
import FactoryTesting
import Testing
@testable import BITAppAttestation
@testable import BITCore
@testable import BITCrypto
@testable import BITJWT
@testable import BITTestingCore
@testable import BITVault

@Suite(.container)
struct KeyAttestationValidatorTests {

  // MARK: Lifecycle

  init() {
    let mockKeyAttestation = KeyAttestationJWT.Mock.sample
    let trustedDids = [ "did:tdw:example.com" ]
    let jwsValidator = JWSValidatorMock<KeyAttestationJWT>()
    let didResolverSpy = DidResolverHelperProtocolSpy()
    let mockSupportedKeyStorageSecurityLevel: [KeyStorageSecurityLevel] = [.iso18045High]
    self.mockKeyAttestation = mockKeyAttestation
    self.jwsValidator = jwsValidator
    self.didResolverSpy = didResolverSpy

    Container.shared.jwsValidator.register { jwsValidator }
    Container.shared.didResolverHelper.register { didResolverSpy }
    Container.shared.attestationServiceTrustedDids.register { trustedDids }
    Container.shared.supportedKeyStorageSecurityLevel.register { mockSupportedKeyStorageSecurityLevel }
    Container.shared.dateBuffer.register { 42 }

    validator = KeyAttestationValidator()
    mockKeyPair = VaultKeyPair.Mock.attestedKey
    didResolverSpy.getDidFromReturnValue = "did:tdw:example.com"
  }

  // MARK: Internal

  @Test
  func validate_parameters_success() async {
    let result = await validator(keyPair: mockKeyPair, with: mockKeyAttestation)

    #expect(result)
  }

  @Test
  func validate_count_success() async {
    _ = await validator(keyPair: mockKeyPair, with: mockKeyAttestation)

    #expect(jwsValidator.validateDateActivationBufferCallsCount == 1)
    #expect(jwsValidator.validateDateActivationBufferReceivedActivationBuffer == 42)
  }

  @Test
  func validate_unsupportedAlgorithm_returnsFalse() async {
    let result = await validator(keyPair: mockKeyPair, with: KeyAttestationJWT.Mock.sampleUnsupportedAlgorithm)

    #expect(!result)
  }

  @Test
  func validate_notTrustedDid_returnsFalse() async {
    didResolverSpy.getDidFromReturnValue = "did:tdw:not-trusted"
    let result = await validator(keyPair: mockKeyPair, with: KeyAttestationJWT.Mock.sampleNotTrusted)

    #expect(!result)
  }

  @Test
  func validate_missingExpiredAt_returnsFalse() async {
    let result = await validator(keyPair: mockKeyPair, with: KeyAttestationJWT.Mock.sampleMissingExpiredAt)

    #expect(!result)
  }

  @Test
  func validate_unsupportedKeyStorage_returnsFalse() async {
    let result = await validator(keyPair: mockKeyPair, with: KeyAttestationJWT.Mock.sampleUnsupportedKeyStorage)

    #expect(!result)
  }

  @Test
  func validate_invalidAttestedKey_returnsFalse() async {
    let result = await validator(keyPair: mockKeyPair, with: KeyAttestationJWT.Mock.sampleInvalidAttestedKeys)

    #expect(!result)
  }

  @Test
  func validate_emptyAttestedKey_returnsFalse() async {
    let result = await validator(keyPair: mockKeyPair, with: KeyAttestationJWT.Mock.sampleEmptyAttestedKeys)

    #expect(!result)
  }

  @Test
  func validate_jwsValidatorThrows_returnsFalse() async {
    jwsValidator.validateDateThrowableError = TestingError.error

    let result = await validator(keyPair: mockKeyPair, with: mockKeyAttestation)

    #expect(!result)
  }

  // MARK: Private

  private let mockKeyAttestation: KeyAttestation
  private let mockKeyPair: VaultKeyPair
  private let validator: KeyAttestationValidator
  private let jwsValidator: JWSValidatorMock<KeyAttestationJWT>
  private let didResolverSpy: DidResolverHelperProtocolSpy

}
