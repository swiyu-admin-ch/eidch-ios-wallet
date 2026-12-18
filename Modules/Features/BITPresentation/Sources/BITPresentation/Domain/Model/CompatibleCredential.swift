import BITClaimsPathPointer
import BITCore
import BITCredentialShared
import BITOpenID
import Foundation

// MARK: - CompatibleCredential

public struct CompatibleCredential: Identifiable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    credential: VerifiableCredential,
    requestedPaths: [ClaimsPathPointer],
    presentingPaths: [ClaimsPathPointer],
    dcqlQueryId: String? = nil)
  {
    self.init(
      credential: credential,
      requestedPaths: requestedPaths,
      presentingPaths: presentingPaths,
      dcqlQueryId: dcqlQueryId,
      presentedItem: credential.presentableBundleItem)
  }

  private init(
    credential: VerifiableCredential,
    requestedPaths: [ClaimsPathPointer],
    presentingPaths: [ClaimsPathPointer],
    dcqlQueryId: String?,
    presentedItem: BundleItem?)
  {
    self.credential = credential
    id = credential.id

    self.requestedPaths = requestedPaths
    self.presentingPaths = presentingPaths
    self.dcqlQueryId = dcqlQueryId
    self.presentedItem = presentedItem
  }

  // MARK: Public

  public let id: UUID
  public let credential: VerifiableCredential
  public let dcqlQueryId: String?
  public let presentedItem: BundleItem?

  public var credentialName: String {
    credential.displays.first?.name ?? "Unknown Credential"
  }

  public var requestedClaimClusters: [CredentialClaimCluster] {
    credential.resolvedClusters.compactMap {
      $0.filtered(toPresentedPaths: presentingPaths)
    }
  }

  // MARK: Internal

  let requestedPaths: [ClaimsPathPointer]
  let presentingPaths: [ClaimsPathPointer]

  func rendered(as credential: VerifiableCredential) -> CompatibleCredential {
    CompatibleCredential(
      credential: credential,
      requestedPaths: requestedPaths,
      presentingPaths: presentingPaths,
      dcqlQueryId: dcqlQueryId,
      presentedItem: presentedItem)
  }
}
