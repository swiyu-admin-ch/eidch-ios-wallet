// swiftlint:disable implicitly_unwrapped_optional force_unwrapping force_try
import BITNetworking
import FactoryKit
import Foundation
import XCTest
@testable import BITAnyCredentialFormat
@testable import BITAppAuth
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITCrypto
@testable import BITJWT
@testable import BITLocalAuthentication
@testable import BITOpenID
@testable import BITPresentation
@testable import BITSdJWT
@testable import BITTestingCore
@testable import BITVault

final class AuthorizationResponseBodyGeneratorTests: XCTestCase {

  // MARK: Internal

  override func setUp() {
    setupMocks()
    success()

    generator = AuthorizationResponseBodyGenerator()
  }

  func testCallAsFunction_WithKeyBinding_ReturnsBody() async throws {
    let response = try await generator(for: compatibleCredentialMock, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)

    assertArguments(for: compatibleCredentialMock, assertKeyPair: true)

    XCTAssertEqual(response.vpToken[Self.mockDcqlQueryId], [Self.mockVpToken])
    XCTAssertEqual(response.asDictionary()["state"] as? String, Self.mockState)
  }

  func testCallAsFunction_WithoutKeyBinding_ReturnsBody() async throws {
    let response = try await generator(for: compatibleCredentialWithoutKeyBindingMock, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)

    assertArguments(for: compatibleCredentialWithoutKeyBindingMock, assertKeyPair: false)

    XCTAssertEqual(response.vpToken[Self.mockDcqlQueryId], [Self.mockVpToken])
    XCTAssertEqual(response.asDictionary()["state"] as? String, Self.mockState)
  }

  func testCallAsFunction_hardwareBoundKeyBinding_resolvesSecureEnclaveKeyPair() async throws {
    let keyBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .hardware)
    spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReturnValue = Self.vaultKeyPair(for: keyBinding.id)

    _ = try await generator(for: compatibleCredential(with: keyBinding), authorizationRequest: mockAuthorizationRequest, withOrigin: nil)

    XCTAssertEqual(spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier, keyBinding.id.uuidString)
    let keyPair = spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginReceivedArguments?.keyPair
    XCTAssertEqual(keyPair?.identifier, keyBinding.id.uuidString)
    XCTAssertEqual(keyPair?.options?.contains(.secureEnclave), true)
  }

  func testCallAsFunction_softwareBoundKeyBinding_resolvesNonSecureEnclaveKeyPair() async throws {
    let keyBinding = KeyBinding(id: UUID(), algorithm: "ES256", bindingType: .software)
    spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReturnValue = Self.vaultKeyPair(for: keyBinding.id)

    _ = try await generator(for: compatibleCredential(with: keyBinding), authorizationRequest: mockAuthorizationRequest, withOrigin: nil)

    XCTAssertEqual(spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier, keyBinding.id.uuidString)
    let keyPair = spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginReceivedArguments?.keyPair
    XCTAssertEqual(keyPair?.identifier, keyBinding.id.uuidString)
    XCTAssertNotEqual(keyPair?.options?.contains(.secureEnclave), true)
  }

  func testCallAsFunction_WithDcApiJwtResponseMode_ReturnsVpTokenDictionaryInBody() async throws {
    let authorizationRequest = try makeAuthorizationRequest(responseMode: .dcApiJWT, clientMetadata: nil)

    let response = try await generator(for: compatibleCredentialMock, authorizationRequest: authorizationRequest, withOrigin: nil)

    let dictionary = response.asDictionary()
    XCTAssertEqual(dictionary["vp_token"] as? [String: [String]], [Self.mockDcqlQueryId: [Self.mockVpToken]])
    XCTAssertFalse(dictionary["vp_token"] is String)
    XCTAssertNil(dictionary["state"])
  }

  func testCallAsFunction_WithDcApiResponseMode_ReturnsVpTokenDictionaryInBody() async throws {
    let authorizationRequest = try makeAuthorizationRequest(responseMode: .dcApi, clientMetadata: nil)

    let response = try await generator(for: compatibleCredentialMock, authorizationRequest: authorizationRequest, withOrigin: nil)

    let dictionary = response.asDictionary()
    XCTAssertEqual(dictionary["vp_token"] as? [String: [String]], [Self.mockDcqlQueryId: [Self.mockVpToken]])
    XCTAssertFalse(dictionary["vp_token"] is String)
    XCTAssertNil(dictionary["state"])
  }

  func testCallAsFunction_selectiveDisclosures_usesRequestedPaths() async throws {
    let requested = [CompatibleCredential.Mock.pathFirstName]
    let credential = CompatibleCredential(
      credential: compatibleCredentialMock.credential,
      requestedPaths: requested,
      presentingPaths: requested + [CompatibleCredential.Mock.pathLastName],
      dcqlQueryId: Self.mockDcqlQueryId)

    _ = try await generator(for: credential, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)

    XCTAssertEqual(spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginReceivedArguments?.paths, requested)
  }

  func testCallAsFunction_missingQueryId_throws() async throws {
    await XCTAssertThrowsErrorAsync(try await generator(for: CompatibleCredential.Mock.BIT, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)) { error in
      XCTAssertEqual(error as? AuthorizationResponseBodyGeneratorError, .missingDcqlQueryId)
    }
  }

  func testCallAsFunction_noPresentedItem_throwsWithoutCreatingTheToken() async throws {
    success()
    var credential = CompatibleCredential.Mock.BIT.credential
    credential.nextPresentableBundleItemId = nil
    let compatibleCredential = CompatibleCredential(credential: credential, presentingPaths: [], dcqlQueryId: Self.mockDcqlQueryId)

    await XCTAssertThrowsErrorAsync(try await generator(for: compatibleCredential, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)) { error in
      XCTAssertEqual(error as? AuthorizationResponseBodyGeneratorError, .missingPresentedItem)
      XCTAssertFalse(spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginCalled)
    }
  }

  func testCallAsFunction_presentsTheItemStoredOnTheCompatibleCredential() async throws {
    let presentedItem = try XCTUnwrap(compatibleCredentialMock.presentedItem)
    var reselected = compatibleCredentialMock.credential
    reselected.nextPresentableBundleItemId = UUID()
    let compatibleCredential = compatibleCredentialMock.rendered(as: reselected)

    _ = try await generator(for: compatibleCredential, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)

    XCTAssertEqual(spyCreateAnyCredentialUseCase.executeFromFormatReceivedArguments?.payload, presentedItem.payload)
    XCTAssertEqual(spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier, presentedItem.keyBinding?.id.uuidString)
  }

  func testCallAsFunction_CreateAnyCredentialUseCaseThrows_ThrowsError() async throws {
    spyCreateAnyCredentialUseCase.executeFromFormatThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await generator(for: compatibleCredentialWithoutKeyBindingMock, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)) { error in
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertTrue(spyCreateAnyCredentialUseCase.executeFromFormatCalled)
    }
  }

  func testCallAsFunction_GetPrivateKeyThrows_ThrowsError() async throws {
    spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await generator(for: compatibleCredentialMock, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)) { error in
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertTrue(spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryCalled)
    }
  }

  func testCallAsFunction_AnyVpTokenGeneratorThrows_ThrowsError() async throws {
    spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginThrowableError = TestingError.error

    await XCTAssertThrowsErrorAsync(try await generator(for: compatibleCredentialMock, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)) { error in
      XCTAssertEqual(error as? TestingError, .error)
      XCTAssertTrue(spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginCalled)
    }
  }

  func testCallAsFunction_userLoggedOut() async throws {
    userSession.isLoggedIn = false

    await XCTAssertThrowsErrorAsync(try await generator(for: compatibleCredentialMock, authorizationRequest: mockAuthorizationRequest, withOrigin: nil)) { error in
      XCTAssertEqual(error as? UserSessionError, .notLoggedIn)
      XCTAssertEqual(userSession.endSessionCallsCount, 1)
    }
  }

  // MARK: Private

  private static let mockVpToken = "vpToken"
  private static let mockDcqlQueryId = "pid"
  private static let mockState = "1234"

  private var mockAnyCredential = AnyCredentialSpy()
  private var mockAuthorizationRequest = AuthorizationRequestJWS.Mock.sample.payload
  private let mockKeyPair = VaultKeyPair.Mock.ES256
  private var generator: AuthorizationResponseBodyGenerator!
  private var spyVpTokenGenerator: AnyVpTokenGeneratorProtocolSpy!
  private var spyKeyManager: KeyManagerProtocolSpy!
  private var spyCreateAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy!
  private var userSession: SessionSpy!

  private var compatibleCredentialMock: CompatibleCredential {
    CompatibleCredential(
      credential: CompatibleCredential.Mock.BIT.credential,
      requestedPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName],
      presentingPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName],
      dcqlQueryId: Self.mockDcqlQueryId)
  }

  private var compatibleCredentialWithoutKeyBindingMock: CompatibleCredential {
    CompatibleCredential(
      credential: CompatibleCredential.Mock.BITWithoutKeyBinding.credential,
      requestedPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName],
      presentingPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName],
      dcqlQueryId: Self.mockDcqlQueryId)
  }

  private static func vaultKeyPair(for id: UUID) -> VaultKeyPair {
    VaultKeyPair(
      identifier: id.uuidString,
      privateKey: VaultKeyPair.Mock.ES256.privateKey,
      algorithm: .eciesEncryptionStandardVariableIVX963SHA256AESGCM)
  }

  private func compatibleCredential(with keyBinding: KeyBinding) -> CompatibleCredential {
    var credential = compatibleCredentialMock.credential
    credential.bundleItems = credential.bundleItems.map {
      BundleItem(id: $0.id, payload: $0.payload, keyBinding: keyBinding)
    }

    return CompatibleCredential(
      credential: credential,
      requestedPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName],
      presentingPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName],
      dcqlQueryId: Self.mockDcqlQueryId)
  }

  // swiftlint:enable all

  private func setupMocks() {
    let spyKeyManager = KeyManagerProtocolSpy()
    self.spyKeyManager = spyKeyManager
    let userSession = SessionSpy()
    self.userSession = userSession
    let spyVpTokenGenerator = AnyVpTokenGeneratorProtocolSpy()
    self.spyVpTokenGenerator = spyVpTokenGenerator
    let spyCreateAnyCredentialUseCase = CreateAnyCredentialUseCaseProtocolSpy()
    self.spyCreateAnyCredentialUseCase = spyCreateAnyCredentialUseCase

    Container.shared.keyManager.register { spyKeyManager }
    Container.shared.userSession.register { userSession }
    Container.shared.anyVpTokenGenerator.register { spyVpTokenGenerator }
    Container.shared.createAnyCredentialUseCase.register { spyCreateAnyCredentialUseCase }

    userSession.isLoggedIn = true
    userSession.context = LAContextProtocolSpy()
  }

  private func success() {
    spyCreateAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential
    spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReturnValue = mockKeyPair
    spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginReturnValue = Self.mockVpToken
  }

  private func assertArguments(for compatibleCredential: CompatibleCredential, assertKeyPair: Bool) {
    let credential = compatibleCredential.credential
    let selectedBundleItem = compatibleCredential.presentedItem!
    XCTAssertEqual(spyCreateAnyCredentialUseCase.executeFromFormatReceivedArguments?.payload, selectedBundleItem.payload)
    XCTAssertEqual(spyCreateAnyCredentialUseCase.executeFromFormatReceivedArguments?.format, credential.format)

    if assertKeyPair {
      XCTAssertEqual(spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.identifier, selectedBundleItem.keyBinding?.id.uuidString)
      XCTAssertEqual(spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryReceivedArguments?.algorithm.rawValue, selectedBundleItem.keyBinding?.algorithm)
    } else {
      XCTAssertFalse(spyKeyManager.getKeyPairWithIdentifierAlgorithmQueryCalled)
    }

    guard let tokenGeneratorArguments = spyVpTokenGenerator.generateAuthorizationRequestCredentialKeyPairPathsWithOriginReceivedArguments else {
      XCTFail("No arguments received")
      return
    }
    XCTAssertEqual(tokenGeneratorArguments.authorizationRequest, mockAuthorizationRequest)
    if assertKeyPair {
      XCTAssertEqual(tokenGeneratorArguments.keyPair, mockKeyPair)
    } else {
      XCTAssertNil(tokenGeneratorArguments.keyPair)
    }
    XCTAssertEqual(tokenGeneratorArguments.paths, [[.string("firstName")], [.string("lastName")]])
  }

  private func makeAuthorizationRequest(
    responseMode: AuthorizationRequest.ResponseMode,
    clientMetadata: ClientMetadata?) throws
    -> AuthorizationRequest
  {
    try AuthorizationRequest(
      dcqlQuery: mockAuthorizationRequest.dcqlQuery,
      state: nil,
      nonce: "nonce",
      responseUri: URL(string: "https://example.com")!,
      clientMetadata: clientMetadata,
      responseType: "vp_token",
      clientId: "did:example:12345",
      responseMode: responseMode,
      scope: nil,
      identityTrustStatement: IdentityTrustStatementJWT.Mock.validSample,
      transactionData: nil)
  }
}
