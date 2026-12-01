import BITOpenID

// MARK: - CredentialIssuanceContext

public struct CredentialIssuanceContext: Sendable {

  // MARK: Public

  public let offer: CredentialOffer
  public let metadataWrapper: CredentialIssuerMetadataWrapper
}

// MARK: Hashable

extension CredentialIssuanceContext: Hashable {
  public static func == (lhs: CredentialIssuanceContext, rhs: CredentialIssuanceContext) -> Bool {
    lhs.offer == rhs.offer
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(offer)
  }
}
