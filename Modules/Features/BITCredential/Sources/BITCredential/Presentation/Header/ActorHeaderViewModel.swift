import BITActivity
import BITCore
import BITL10n
import BITNonCompliance
import FactoryKit
import Foundation

// MARK: - ActorHeaderViewModel

public struct ActorHeaderViewModel: Equatable {

  // MARK: Lifecycle

  public init(name: String? = nil, identityTrust: IdentityTrust, actorCompliance: ActorCompliance, imageData: Data? = nil) {
    self.init(
      name: name,
      identityTrust: identityTrust,
      imageData: imageData,
      nonComplianceReason: actorCompliance.nonComplianceReason)
  }

  public init(
    name: String? = nil,
    actorTrust: ActorTrust,
    imageData: Data? = nil,
    nonComplianceReason: String? = nil)
  {
    self.init(
      name: name,
      identityTrust: actorTrust.identity,
      imageData: imageData,
      nonComplianceReason: nonComplianceReason)
  }

  public init(
    name: String? = nil,
    identityTrust: IdentityTrust,
    imageData: Data? = nil,
    nonComplianceReason: String? = nil)
  {
    self.name = name ?? L10n.tkErrorNotregisteredTitle
    self.identityTrust = identityTrust
    self.imageData = imageData
    self.nonComplianceReason = nonComplianceReason
  }

  // MARK: Public

  public let name: String
  public let imageData: Data?
  public let nonComplianceReason: String?

  // MARK: Internal

  let identityTrust: IdentityTrust

  var actorInformation: ActorInformation {
    ActorInformation(
      identityTrust: identityTrust,
      actorName: name,
      imageData: imageData)
  }

  var nonComplianceActorInformation: ActorInformation {
    ActorInformation(
      identityTrust: identityTrust,
      actorName: name,
      imageData: imageData,
      nonComplianceReason: nonComplianceReason)
  }

  var showsTrustBadge: Bool {
    identityTrust == .trusted || identityTrust == .trustedCheckApp
  }

  var isNonCompliant: Bool {
    nonComplianceReason != nil
  }
}

extension ActorCompliance {
  fileprivate var nonComplianceReason: String? {
    guard case .notCompliant(let localizedReason) = self else { return nil }
    return localizedReason?.getPreferredDisplay(considering: Container.shared.preferredUserLanguageCodes()) ?? L10n.tkNonComplianceReasonFallback
  }
}

extension ActorTrust {
  fileprivate var identity: IdentityTrust {
    switch self {
    case .trusted:
      .trusted
    case .trustedCheckApp:
      .trustedCheckApp
    case .untrusted:
      .untrusted
    case .unknown:
      .unknown
    }
  }
}
