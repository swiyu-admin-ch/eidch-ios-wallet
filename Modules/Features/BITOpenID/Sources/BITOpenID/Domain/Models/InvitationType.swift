import BITCore
import FactoryKit
import Foundation

// MARK: - InvitationType

public enum InvitationType {
  case credentialOffer(CredentialOffer)
  case presentation
  case proximityEngagement
}

extension InvitationType {

  // MARK: Public

  public static let proximityEngagementSchemes = ["mdoc"]

  public static var credentialOfferSchemes: [String] {
    Container.shared.credentialOfferSchemes()
  }

  public static var presentationSchemes: [String] {
    presentationStandardSchemes + Container.shared.presentationSchemes()
  }

  // MARK: Private

  private static let presentationStandardSchemes = ["https"]
}
