import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITOpenID
import BITSdJWT
import FactoryKit
import Foundation
import Spyable

// MARK: - CredentialStatusValidatorProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol CredentialStatusValidatorProtocol: Sendable {
  func callAsFunction(_ credential: VerifiableCredential) async throws -> [UUID: CredentialStatus]
  func validUntil(of credential: VerifiableCredential) async throws -> Date?
}

// MARK: - CredentialStatusValidator

struct CredentialStatusValidator: CredentialStatusValidatorProtocol {

  // MARK: Internal

  func callAsFunction(_ credential: VerifiableCredential) async throws -> [UUID: CredentialStatus] {
    guard !credential.bundleItems.isEmpty else {
      throw CredentialStatusValidatorError.missingBundleItem
    }

    var checkedItems = [CheckedItem]()
    var unreadableItemIds = [UUID]()
    var parseError: Error?
    for bundleItem in credential.bundleItems {
      do {
        let parsedCredential = try await createAnyCredentialUseCase.execute(from: bundleItem.payload, format: credential.format)
        checkedItems.append(CheckedItem(id: bundleItem.id, credential: parsedCredential, validity: dateValidity(of: parsedCredential)))
      } catch {
        unreadableItemIds.append(bundleItem.id)
        parseError = error
      }
    }

    if checkedItems.isEmpty, let parseError {
      throw parseError
    }

    let validatorStatuses = await validatorStatuses(of: checkedItems.filter { $0.validity != .expired })
    let checkedStatuses = checkedItems.map { item in
      (item.id, status(validity: item.validity, validatorStatus: validatorStatuses[item.id] ?? .unknown))
    }
    return Dictionary(uniqueKeysWithValues: checkedStatuses + unreadableItemIds.map { ($0, CredentialStatus.unknown) })
  }

  func validUntil(of credential: VerifiableCredential) async throws -> Date? {
    try await anyCredential(of: credential).validUntil
  }

  // MARK: Private

  private enum DateValidity {
    case valid
    case notYetValid
    case expired
    case businessExpired
  }

  private struct CheckedItem {
    let id: UUID
    let credential: AnyCredential
    let validity: DateValidity
  }

  private struct StatusCheck: Hashable {
    let type: AnyStatusType
    let issuer: String
  }

  @Injected(\.createAnyCredentialUseCase) private var createAnyCredentialUseCase
  @Injected(\.statusValidators) private var validators: [AnyStatusType: any AnyStatusCheckValidatorProtocol]
  @Injected(\.dateBuffer) private var dateBuffer: TimeInterval

  private func validatorStatuses(of items: [CheckedItem]) async -> [UUID: VcStatus] {
    let checkableItems = items.compactMap { item in
      item.credential.status.map { (id: item.id, status: $0, check: StatusCheck(type: $0.type, issuer: item.credential.issuer)) }
    }
    var statuses = [UUID: VcStatus]()
    for (check, group) in Dictionary(grouping: checkableItems, by: { $0.check }) {
      guard let validator = validators[check.type] else { continue }
      let results = await validator.validate(statuses: group.map(\.status), issuer: check.issuer)
      for (item, result) in zip(group, results) {
        statuses[item.id] = result
      }
    }
    return statuses
  }

  private func status(validity: DateValidity, validatorStatus: VcStatus) -> CredentialStatus {
    if validity == .expired {
      return .expired
    }

    if validatorStatus == .revoked {
      return .revoked
    }

    if validity == .businessExpired {
      return .businessExpired
    }

    if validity == .notYetValid {
      return .notYetValid
    }

    return CredentialStatus(validatorStatus)
  }

  private func anyCredential(of credential: VerifiableCredential) async throws -> AnyCredential {
    guard let bundleItem = credential.displayBundleItem else {
      throw CredentialStatusValidatorError.missingBundleItem
    }
    return try await createAnyCredentialUseCase.execute(from: bundleItem.payload, format: credential.format)
  }

  private func dateValidity(of anyCredential: AnyCredential) -> DateValidity {
    let now = Container.shared.currentDate()
    if let validFrom = anyCredential.validFrom, validFrom > now.addingTimeInterval(dateBuffer) {
      return .notYetValid
    }

    if let validUntil = anyCredential.validUntil, validUntil < now {
      return .expired
    }

    if let businessExpiresAt = (anyCredential as? VcSdJWS)?.businessExpiryDate, businessExpiresAt < now {
      return .businessExpired
    }

    return .valid
  }
}

extension CredentialStatus {

  init(_ vcStatus: VcStatus) {
    self = switch vcStatus {
    case .valid:
      .valid
    case .revoked:
      .revoked
    case .suspended:
      .suspended
    case .unsupported:
      .unsupported
    case .unknown:
      .unknown
    }
  }
}

// MARK: - CredentialStatusValidatorError

enum CredentialStatusValidatorError: String, AppError {
  case missingBundleItem = "CS000"

  var failureReason: String? {
    switch self {
    case .missingBundleItem: "Credential has no bundle item to check the status of"
    }
  }
}
