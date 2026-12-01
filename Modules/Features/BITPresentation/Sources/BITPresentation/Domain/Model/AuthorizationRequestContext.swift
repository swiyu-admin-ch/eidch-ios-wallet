import BITCore
import BITCredential
import BITNonCompliance
import BITOpenID
import Foundation
import Spyable

// MARK: - AuthorizationRequestContext

public class AuthorizationRequestContext: Equatable, @unchecked Sendable {

  // MARK: Lifecycle

  public init(
    authorizationRequestJWS: AuthorizationRequestJWS,
    compatibleCredentials: [CompatibleCredential],
    transport: PresentationTransport = .network,
    origin: String? = nil)
  {
    self.authorizationRequestJWS = authorizationRequestJWS
    self.compatibleCredentials = compatibleCredentials
    self.transport = transport
    self.origin = origin
    if compatibleCredentials.count == 1 {
      selectedCredential = compatibleCredentials.first
    }
  }

  // MARK: Public

  public var actorCompliance = ActorCompliance.compliant
  public let compatibleCredentials: [CompatibleCredential]
  public var transport: PresentationTransport
  public let origin: String?

  public var hasVerifiedQuery: Bool {
    switch transport {
    case .network:
      authorizationRequestJWS.payload.verificationQueryPublicStatement != nil
    case .proximity:
      true
    }
  }

  public var isCheckApp: Bool {
    transport == .proximity
  }

  public var responseUri: URL? {
    authorizationRequest.responseUri
  }

  // MARK: Internal

  let authorizationRequestJWS: AuthorizationRequestJWS

  var selectedCredential: CompatibleCredential?

  var authorizationRequest: AuthorizationRequest {
    authorizationRequestJWS.payload
  }

  var verifierDisplays: [VerifierDisplay] {
    let logos = authorizationRequest.clientMetadata?.logoUri?.getAllDisplays() ?? [:]
    let locales = Set(verifierNames.keys)
      .union(logos.keys)
      .sorted()
    return locales.map(createVerifierDisplay)
  }

  func getPreferredVerifierDisplay(considering languageCodes: [UserLanguageCode]) -> VerifierDisplay {
    let logo = authorizationRequest.clientMetadata?.logoUri?.getPreferredDisplay(considering: languageCodes)
    let name = verifierNames.findValue(considering: languageCodes, fallback: "entityName")
    return VerifierDisplay(name: name, logo: logo?.dataURLData, isCheckApp: isCheckApp, actorCompliance: actorCompliance)
  }

  // MARK: Private

  private var verifierNames: [String: String] {
    guard let idTS = authorizationRequest.identityTrustStatement?.payload else {
      // proximity flow, so no idTS available, use what we get
      return authorizationRequest.clientMetadata?.clientName?.getAllDisplays() ?? [:]
    }
    return idTS.entityNames.getAllDisplays()
  }

  private func createVerifierDisplay(locale: String) -> VerifierDisplay {
    let name = verifierNames.findValue(considering: [locale], fallback: "entityName")
    let logo = authorizationRequest.clientMetadata?.logoUri?.getPreferredDisplay(considering: [locale])
    return VerifierDisplay(
      name: name,
      locale: locale,
      logo: logo?.dataURLData,
      isCheckApp: isCheckApp,
      actorCompliance: actorCompliance)
  }
}

// MARK: Hashable

extension AuthorizationRequestContext: Hashable {
  public static func == (lhs: AuthorizationRequestContext, rhs: AuthorizationRequestContext) -> Bool {
    ObjectIdentifier(lhs) == ObjectIdentifier(rhs)
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(ObjectIdentifier(self))
  }
}

#if DEBUG

extension AuthorizationRequestContext {

  // MARK: Lifecycle

  public convenience init(
    authorizationRequestJWS: AuthorizationRequestJWS,
    compatibleCredentials: [CompatibleCredential],
    actorCompliance: ActorCompliance = .compliant,
    transport: PresentationTransport = .network,
    origin: String? = nil)
  {
    self.init(
      authorizationRequestJWS: authorizationRequestJWS,
      compatibleCredentials: compatibleCredentials,
      transport: transport,
      origin: origin)
    self.actorCompliance = actorCompliance
  }

  // MARK: Internal

  enum Mock {
    static let vcSdJwtSample = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.sample, compatibleCredentials: [CompatibleCredential.Mock.BIT])
    static let vcSdJwtSampleProximity = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT, compatibleCredentials: [CompatibleCredential.Mock.BIT], transport: .proximity)
    static let sampleWithoutVerifiedQuery = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery, compatibleCredentials: CompatibleCredential.Mock.array)
    static let vcSdJwtWithoutVerifiedQuery = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.identityTrustedWithoutVerifiedQuery, compatibleCredentials: [CompatibleCredential.Mock.BIT])
  }
}
#endif
