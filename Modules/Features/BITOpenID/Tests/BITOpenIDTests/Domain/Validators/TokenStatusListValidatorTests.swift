import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITJWT
@testable import BITOpenID
@testable import BITSdJWT
@testable import BITTestingCore

// MARK: - TokenStatusListValidatorTests

@Suite(.container)
struct TokenStatusListValidatorTests {

  // MARK: Lifecycle

  init() throws {
    didResolverSpy.getDidFromReturnValue = Self.issuerMock
    didResolverSpy.getURLFromReturnValue = try #require(URL(string: "https://\(Self.baseRegistryDomain)/api/v1/did/example"))
    openID4VCIRepositorySpy.fetchCredentialStatusFromReturnValue = jwsMock
    tokenStatusListDecoderSpy.decodeIndexReturnValue = StatusCode(0)

    Container.shared.openID4VCIRepository.register { [openID4VCIRepositorySpy] in openID4VCIRepositorySpy }
    Container.shared.tokenStatusListDecoder.register { [tokenStatusListDecoderSpy] in tokenStatusListDecoderSpy }
    Container.shared.jwsValidator.register { [jwsValidatorMock] in jwsValidatorMock }
    Container.shared.didResolverHelper.register { [didResolverSpy] in didResolverSpy }
    Container.shared.statusRegistryMapping.register { [Self.baseRegistryDomain: Self.statusRegistryDomain] }
    Container.shared.trustEnvironmentDidRegex.register { #/^did:tdw:example$/# }

    validator = TokenStatusListValidator()
  }

  // MARK: Internal

  @Test(arguments: [
    (StatusCode(0), VcStatus.valid),
    (StatusCode(1), VcStatus.revoked),
    (StatusCode(2), VcStatus.suspended),
    (StatusCode(3), VcStatus.unsupported),
  ])
  func validate_statusCode_returnsMatchingStatus(statusCode: StatusCode, expectedStatus: VcStatus) async {
    tokenStatusListDecoderSpy.decodeIndexReturnValue = statusCode

    let result = await validator.validate(mockStatus, issuer: Self.issuerMock)

    #expect(result == expectedStatus)
  }

  @Test
  func validate_validCredential_passesArguments() async {
    _ = await validator.validate(mockStatus, issuer: Self.issuerMock)

    #expect(tokenStatusListDecoderSpy.decodeIndexReceivedArguments?.jws == jwsMock)
    #expect(tokenStatusListDecoderSpy.decodeIndexReceivedArguments?.index == Self.indexMock)
    #expect(jwsValidatorMock.validateDateActivationBufferReceivedJws as? JWS<TokenStatusList> == jwsMock)
    #expect(didResolverSpy.getURLFromReceivedDid == Self.issuerMock)
  }

  @Test
  func validate_fetchThrowsError_returnsUnknown() async {
    openID4VCIRepositorySpy.fetchCredentialStatusFromThrowableError = TestingError.error

    let result = await validator.validate(mockStatus, issuer: Self.issuerMock)

    #expect(result == .unknown)
  }

  @Test
  func validate_statusListWithUntrustedUriHost_returnsUnknown() async {
    let status = VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: Self.indexMock, uri: Self.untrustedStatusListUriMock))

    let result = await validator.validate(status, issuer: Self.issuerMock)

    #expect(result == .unknown)
  }

  @Test
  func validate_statusListWithInvalidSubject_returnsUnknown() async {
    openID4VCIRepositorySpy.fetchCredentialStatusFromReturnValue = Self.statusListJws(subject: "invalid")

    let result = await validator.validate(mockStatus, issuer: Self.issuerMock)

    #expect(result == .unknown)
  }

  @Test
  func validate_statusListWithInvalidKidDid_returnsUnknown() async {
    didResolverSpy.getDidFromReturnValue = "invalid"

    let result = await validator.validate(mockStatus, issuer: Self.issuerMock)

    #expect(result == .unknown)
  }

  @Test
  func validate_statusListInvalidSignature_returnsUnknown() async {
    jwsValidatorMock.validateDateThrowableError = TestingError.error

    let result = await validator.validate(mockStatus, issuer: Self.issuerMock)

    #expect(result == .unknown)
  }

  @Test
  func validateStatuses_threeItemsOnOneUri_fetchesAndValidatesStatusListOnce() async {
    tokenStatusListDecoderSpy.decodeIndexClosure = { _, index in StatusCode(index) }
    let statuses = (0..<3).map { VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: $0, uri: Self.statusListUriMock)) }

    let result = await validator.validate(statuses: statuses, issuer: Self.issuerMock)

    #expect(result == [.valid, .revoked, .suspended])
    #expect(openID4VCIRepositorySpy.fetchCredentialStatusFromCallsCount == 1)
    #expect(jwsValidatorMock.validateDateActivationBufferCallsCount == 1)
    #expect(tokenStatusListDecoderSpy.decodeIndexCallsCount == 3)
  }

  @Test
  func validateStatuses_twoUris_fetchesEachStatusListOnce() async {
    stubStatusLists(failing: [])
    let statuses = [
      VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: 1, uri: Self.statusListUriMock)),
      VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: 2, uri: Self.otherStatusListUriMock)),
      VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: 3, uri: Self.statusListUriMock)),
    ]

    let result = await validator.validate(statuses: statuses, issuer: Self.issuerMock)

    #expect(result == [.valid, .valid, .valid])
    #expect(openID4VCIRepositorySpy.fetchCredentialStatusFromCallsCount == 2)
    #expect(Set(openID4VCIRepositorySpy.fetchCredentialStatusFromReceivedInvocations.map(\.absoluteString)) == [Self.statusListUriMock, Self.otherStatusListUriMock])
  }

  @Test
  func validateStatuses_oneUriFails_returnsUnknownForItsItemsOnly() async {
    stubStatusLists(failing: [Self.otherStatusListUriMock])
    tokenStatusListDecoderSpy.decodeIndexReturnValue = StatusCode(1)
    let statuses = [
      VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: 1, uri: Self.statusListUriMock)),
      VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: 2, uri: Self.otherStatusListUriMock)),
    ]

    let result = await validator.validate(statuses: statuses, issuer: Self.issuerMock)

    #expect(result == [.revoked, .unknown])
  }

  @Test
  func validateStatuses_untrustedUri_returnsUnknownWithoutFetching() async {
    let statuses = (0..<2).map { VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: $0, uri: Self.untrustedStatusListUriMock)) }

    let result = await validator.validate(statuses: statuses, issuer: Self.issuerMock)

    #expect(result == [.unknown, .unknown])
    #expect(!openID4VCIRepositorySpy.fetchCredentialStatusFromCalled)
  }

  @Test
  func validateStatuses_noStatuses_returnsEmpty() async {
    let result = await validator.validate(statuses: [], issuer: Self.issuerMock)

    #expect(result.isEmpty)
    #expect(!openID4VCIRepositorySpy.fetchCredentialStatusFromCalled)
  }

  // MARK: Private

  private static let baseRegistryDomain = "identifier-reg.example.com"
  private static let statusRegistryDomain = "status-registry.example.com"
  private static let statusListUriMock = "https://\(statusRegistryDomain)/statuslist/example.jwt"
  private static let otherStatusListUriMock = "https://\(statusRegistryDomain)/statuslist/other.jwt"
  private static let untrustedStatusListUriMock = "https://untrusted.example.com/statuslist/untrusted.jwt"
  private static let issuerMock = "did:tdw:example"
  private static let indexMock = 285

  private let validator: TokenStatusListValidator

  private let jwsMock = Self.statusListJws(subject: Self.statusListUriMock)
  private let mockStatus = VcSdJwtTokenStatus(statusList: VcSdJwtTokenStatus.StatusList(index: indexMock, uri: statusListUriMock))

  private let openID4VCIRepositorySpy = OpenID4VCIRepositoryProtocolSpy()
  private let tokenStatusListDecoderSpy = TokenStatusListDecoderProtocolSpy()
  private let jwsValidatorMock = JWSValidatorMock<TokenStatusList>()
  private let didResolverSpy = DidResolverHelperProtocolSpy()

  private static func statusListJws(subject: String) -> JWS<TokenStatusList> {
    let sample = TokenStatusList.Mock.sample
    let payload = TokenStatusList(subject: subject, issuedAt: sample.payload.issuedAt, statusList: sample.payload.statusList)
    return JWS(payload: payload, rawPayload: sample.rawPayload, rawJWS: sample.rawJWS, header: sample.header)
  }

  private func stubStatusLists(failing failingUris: Set<String>) {
    openID4VCIRepositorySpy.fetchCredentialStatusFromClosure = { url in
      guard !failingUris.contains(url.absoluteString) else { throw TestingError.error }
      return Self.statusListJws(subject: url.absoluteString)
    }
  }
}
