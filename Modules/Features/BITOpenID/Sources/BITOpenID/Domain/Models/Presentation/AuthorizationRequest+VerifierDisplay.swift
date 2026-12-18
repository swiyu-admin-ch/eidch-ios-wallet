import BITCore
import Foundation

// MARK: - AuthorizationRequest.VerifierDisplay

extension AuthorizationRequest {
  public struct VerifierDisplay: Equatable, Sendable {
    public let locale: UserLocale?
    public let name: String?
    public let logo: Data?
  }
}

extension AuthorizationRequest {

  // MARK: Public

  public var verifierDisplays: [VerifierDisplay] {
    let names = verifierNames
    let logos = clientMetadata?.logoUri?.getAllDisplays() ?? [:]
    return Set(names.keys)
      .union(logos.keys)
      .sorted()
      .map { locale in
        VerifierDisplay(
          locale: locale,
          name: names.findValue(considering: [locale], fallback: Self.nameFallback),
          logo: clientMetadata?.logoUri?.getPreferredDisplay(considering: [locale])?.dataURLData)
      }
  }

  public func preferredVerifierDisplay(considering locales: [UserLocale]) -> VerifierDisplay {
    VerifierDisplay(
      locale: nil,
      name: verifierNames.findValue(considering: locales, fallback: Self.nameFallback),
      logo: clientMetadata?.logoUri?.getPreferredDisplay(considering: locales)?.dataURLData)
  }

  // MARK: Private

  private static let nameFallback = "entityName"

  private var verifierNames: [String: String] {
    guard let identityTrustStatement = identityTrustStatement?.payload else {
      return clientMetadata?.clientName?.getAllDisplays() ?? [:]
    }
    return identityTrustStatement.entityNames.getAllDisplays()
  }
}
