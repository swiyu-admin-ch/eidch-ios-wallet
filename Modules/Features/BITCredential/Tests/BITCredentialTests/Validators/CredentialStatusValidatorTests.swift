// swiftlint:disable implicitly_unwrapped_optional force_unwrapping

import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITSdJWT
@testable import BITTestingCore

// MARK: - CredentialStatusValidatorTests

@Suite(.container)
struct CredentialStatusValidatorTests {

  // MARK: Lifecycle

  init() {
    registerMocks()
    createSuccessState()
    validator = CredentialStatusValidator()
  }

  // MARK: Internal

  @Test
  func callAsFunction_argumentsPassed() async throws {
    _ = try await validator(credentialMock)

    #expect(createAnyCredentialUseCase.executeFromFormatCallsCount == 1)
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.payload == credentialMock.displayBundleItem?.payload)
    #expect(createAnyCredentialUseCase.executeFromFormatReceivedArguments?.format == credentialMock.format)

    #expect(statusValidator.validateStatusesIssuerCallsCount == 1)
    #expect(statusValidator.validateStatusesIssuerReceivedArguments?.statuses.map(\.type) == [Self.statusMock.type])
    #expect(statusValidator.validateStatusesIssuerReceivedArguments?.issuer == Self.issuerMock)
  }

  @Test
  func callAsFunction_valid_returnsValid() async throws {
    statusValidator.validateStatusesIssuerReturnValue = [.valid]

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .valid])
  }

  @Test
  func callAsFunction_suspended_returnsSuspended() async throws {
    statusValidator.validateStatusesIssuerReturnValue = [.suspended]

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .suspended])
  }

  @Test
  func callAsFunction_revoked_returnsRevoked() async throws {
    statusValidator.validateStatusesIssuerReturnValue = [.revoked]

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .revoked])
  }

  @Test
  func callAsFunction_unsupported_returnsUnsupported() async throws {
    statusValidator.validateStatusesIssuerReturnValue = [.unsupported]

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .unsupported])
  }

  @Test
  func callAsFunction_unknownValidatorStatus_returnsUnknown() async throws {
    statusValidator.validateStatusesIssuerReturnValue = [.unknown]

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .unknown])
  }

  @Test
  func callAsFunction_noStatus_returnsUnknown() async throws {
    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential(status: nil)

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .unknown])
    #expect(!statusValidator.validateStatusesIssuerCalled)
  }

  @Test
  mutating func callAsFunction_noValidator_returnsUnknown() async throws {
    Container.shared.statusValidators.register { [:] }
    validator = CredentialStatusValidator()

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .unknown])
  }

  @Test
  func callAsFunction_justNotExpired_returnsValid() async throws {
    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential(validUntil: Self.testDate)

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .valid])
  }

  @Test
  func callAsFunction_expired_returnsExpired() async throws {
    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential(validUntil: Self.testDate.addingTimeInterval(-1))

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .expired])
    #expect(!statusValidator.validateStatusesIssuerCalled)
  }

  @Test
  func callAsFunction_validFromWithinBuffer_returnsValid() async throws {
    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential(validFrom: Self.testDate.addingTimeInterval(Self.buffer))

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .valid])
  }

  @Test
  func callAsFunction_validFromOutsideBuffer_returnsNotYetValid() async throws {
    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential(validFrom: Self.testDate.addingTimeInterval(Self.buffer + 1))

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .notYetValid])
  }

  @Test
  func callAsFunction_notYetValidAndRevoked_returnsRevoked() async throws {
    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential(validFrom: Self.testDate.addingTimeInterval(Self.buffer) + 1)
    statusValidator.validateStatusesIssuerReturnValue = [.revoked]

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .revoked])
  }

  @Test
  mutating func callAsFunction_justNotBusinessExpired_returnsValid() async throws {
    let startOfDay = Self.testDate.startOfDayInUTC
    Container.shared.currentDate.register { startOfDay.addingTimeInterval(.days(1)) }
    createAnyCredentialUseCase.executeFromFormatReturnValue = VcSdJWS.Mock.create(expiryDate: startOfDay.businessFormatted)
    validator = CredentialStatusValidator()

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .valid])
  }

  @Test
  mutating func callAsFunction_businessExpired_returnsBusinessExpired() async throws {
    let startOfDay = Self.testDate.startOfDayInUTC
    Container.shared.currentDate.register { startOfDay.addingTimeInterval(.days(1) + 1) }
    createAnyCredentialUseCase.executeFromFormatReturnValue = VcSdJWS.Mock.create(expiryDate: startOfDay.businessFormatted)
    validator = CredentialStatusValidator()

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .businessExpired])
  }

  @Test
  mutating func callAsFunction_businessExpiredAndRevoked_returnsRevoked() async throws {
    let startOfDay = Self.testDate.startOfDayInUTC
    Container.shared.currentDate.register { startOfDay.addingTimeInterval(.days(1) + 1) }
    createAnyCredentialUseCase.executeFromFormatReturnValue = VcSdJWS.Mock.create(expiryDate: startOfDay.businessFormatted)
    statusValidator.validateStatusesIssuerReturnValue = [.revoked]
    validator = CredentialStatusValidator()

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .revoked])
  }

  @Test
  func callAsFunction_expiredAndRevoked_returnsExpiredWithoutCheckingTheStatusList() async throws {
    createAnyCredentialUseCase.executeFromFormatReturnValue = mockAnyCredential(validUntil: Self.testDate.addingTimeInterval(-1))
    statusValidator.validateStatusesIssuerReturnValue = [.revoked]

    let result = try await validator(credentialMock)

    #expect(result == [itemId: .expired])
    #expect(statusValidator.validateStatusesIssuerCalled == false)
  }

  @Test
  mutating func validUntil_isTheExpClaimNotTheEarlierExpiryDate() async throws {
    let startOfDay = Self.testDate.startOfDayInUTC
    createAnyCredentialUseCase.executeFromFormatReturnValue = VcSdJWS.Mock.create(
      expiredAt: startOfDay.addingTimeInterval(.days(10)),
      expiryDate: startOfDay.businessFormatted)
    validator = CredentialStatusValidator()

    let validUntil = try await validator.validUntil(of: credentialMock)

    #expect(validUntil == startOfDay.addingTimeInterval(.days(10)))
  }

  @Test
  func callAsFunction_noBundleItem_throwsMissingBundleItem() async {
    var credential = credentialMock
    credential.bundleItems = []

    await #expect(throws: CredentialStatusValidatorError.missingBundleItem) {
      _ = try await validator(credential)
    }
  }

  @Test
  func callAsFunction_severalItems_checksEveryItemInOneValidatorCall() async throws {
    let credential = makeCredential(itemCount: 3)
    statusValidator.validateStatusesIssuerReturnValue = [.revoked, .valid, .suspended]

    let result = try await validator(credential)

    #expect(createAnyCredentialUseCase.executeFromFormatCallsCount == 3)
    #expect(statusValidator.validateStatusesIssuerCallsCount == 1)
    #expect(statusValidator.validateStatusesIssuerReceivedArguments?.statuses.count == 3)
    #expect(result == [
      credential.bundleItems[0].id: .revoked,
      credential.bundleItems[1].id: .valid,
      credential.bundleItems[2].id: .suspended,
    ])
  }

  @Test
  func callAsFunction_noDisplayedItem_stillChecksEveryItem() async throws {
    var credential = makeCredential(itemCount: 2)
    credential.nextPresentableBundleItemId = nil
    credential.displayBundleItemId = nil
    statusValidator.validateStatusesIssuerReturnValue = [.valid, .revoked]

    let result = try await validator(credential)

    #expect(result == [credential.bundleItems[0].id: .valid, credential.bundleItems[1].id: .revoked])
  }

  @Test
  func callAsFunction_expiredItemInTheBatch_isExpiredWithoutCheckingItsStatusList() async throws {
    let credential = makeCredential(itemCount: 2)
    let expiredCredential = mockAnyCredential(validUntil: Self.testDate.addingTimeInterval(-1))
    let validCredential = mockAnyCredential()
    let expiredPayload = credential.bundleItems[0].payload
    createAnyCredentialUseCase.executeFromFormatClosure = { payload, _ in
      payload == expiredPayload ? expiredCredential : validCredential
    }
    statusValidator.validateStatusesIssuerReturnValue = [.revoked]

    let result = try await validator(credential)

    #expect(statusValidator.validateStatusesIssuerReceivedArguments?.statuses.count == 1)
    #expect(result == [credential.bundleItems[0].id: .expired, credential.bundleItems[1].id: .revoked])
  }

  @Test
  func callAsFunction_itemsOfDifferentIssuers_checksEachIssuerSeparately() async throws {
    let credential = makeCredential(itemCount: 2)
    let firstCredential = mockAnyCredential(issuer: "first")
    let secondCredential = mockAnyCredential(issuer: "second")
    let firstPayload = credential.bundleItems[0].payload
    createAnyCredentialUseCase.executeFromFormatClosure = { payload, _ in
      payload == firstPayload ? firstCredential : secondCredential
    }
    statusValidator.validateStatusesIssuerClosure = { _, issuer in
      issuer == "first" ? [.valid] : [.revoked]
    }

    let result = try await validator(credential)

    #expect(statusValidator.validateStatusesIssuerCallsCount == 2)
    #expect(result == [credential.bundleItems[0].id: .valid, credential.bundleItems[1].id: .revoked])
  }

  @Test
  func callAsFunction_oneUnreadableItem_isUnknownAndTheOthersAreStillChecked() async throws {
    let credential = makeCredential(itemCount: 2)
    let unreadablePayload = credential.bundleItems[0].payload
    let readableCredential = mockAnyCredential()
    createAnyCredentialUseCase.executeFromFormatClosure = { payload, _ in
      guard payload != unreadablePayload else { throw TestingError.error }
      return readableCredential
    }
    statusValidator.validateStatusesIssuerReturnValue = [.revoked]

    let result = try await validator(credential)

    #expect(statusValidator.validateStatusesIssuerReceivedArguments?.statuses.count == 1)
    #expect(result == [credential.bundleItems[0].id: .unknown, credential.bundleItems[1].id: .revoked])
  }

  @Test
  func callAsFunction_createAnyCredentialThrows_rethrowsError() async {
    createAnyCredentialUseCase.executeFromFormatThrowableError = TestingError.error

    await #expect(throws: TestingError.self) {
      _ = try await validator(credentialMock)
    }
  }

  // MARK: Private

  private static let buffer: TimeInterval = 5
  private static let testDate = Date(timeIntervalSince1970: 1_700_000_000)
  private static let issuerMock = "issuer"

  private static let statusMock = AnyStatusSpy()

  private let credentialMock = VerifiableCredential.Mock.sample
  private let itemId = VerifiableCredential.Mock.sample.bundleItems[0].id
  private var anyCredentialMock: AnyCredentialSpy!
  private let sdJwtCredentialMock = VcSdJWS.Mock.sample

  private var validator: CredentialStatusValidator!

  private var createAnyCredentialUseCase: CreateAnyCredentialUseCaseProtocolSpy!
  private var statusValidator: AnyStatusCheckValidatorProtocolSpy!

  private mutating func registerMocks() {
    Self.statusMock.type = .tokenStatusList
    anyCredentialMock = mockAnyCredential(status: Self.statusMock)

    let createAnyCredentialUseCase = CreateAnyCredentialUseCaseProtocolSpy()
    let statusValidator = AnyStatusCheckValidatorProtocolSpy()

    self.createAnyCredentialUseCase = createAnyCredentialUseCase
    self.statusValidator = statusValidator

    Container.shared.createAnyCredentialUseCase.register { createAnyCredentialUseCase }
    Container.shared.statusValidators.register { [.tokenStatusList: statusValidator] }

    Container.shared.dateBuffer.register { Self.buffer }
    Container.shared.currentDate.register { Self.testDate }
  }

  private func mockAnyCredential(status: AnyStatus? = statusMock, issuer: String = issuerMock, validFrom: Date? = nil, validUntil: Date? = nil) -> AnyCredentialSpy {
    let credential = AnyCredentialSpy()
    credential.status = status
    credential.issuer = issuer
    credential.validFrom = validFrom
    credential.validUntil = validUntil
    return credential
  }

  private func makeCredential(itemCount: Int) -> VerifiableCredential {
    var credential = credentialMock
    credential.bundleItems = (0..<itemCount).map { BundleItem(payload: Data("item-\($0)".utf8)) }
    credential.nextPresentableBundleItemId = credential.bundleItems.first?.id
    return credential
  }

  private func createSuccessState() {
    createAnyCredentialUseCase.executeFromFormatReturnValue = anyCredentialMock
    statusValidator.validateStatusesIssuerReturnValue = [.valid]
  }
}

extension Date {
  fileprivate var businessFormatted: String {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: "UTC")
    return formatter.string(from: self)
  }

  fileprivate var startOfDayInUTC: Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    return calendar.startOfDay(for: self)
  }
}
