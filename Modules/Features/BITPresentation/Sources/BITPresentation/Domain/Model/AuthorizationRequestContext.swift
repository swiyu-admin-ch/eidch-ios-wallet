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
    hasVerifiedQuery: Bool = true,
    transport: PresentationTransport = .network,
    origin: String? = nil)
  {
    self.authorizationRequestJWS = authorizationRequestJWS
    self.compatibleCredentials = compatibleCredentials
    self.hasVerifiedQuery = hasVerifiedQuery
    self.transport = transport
    self.origin = origin
    if compatibleCredentials.count == 1 {
      selectedCredential = compatibleCredentials.first
    }
  }

  // MARK: Public

  public var actorCompliance = ActorCompliance.compliant
  public var nonComplianceStatement: Data?
  public let compatibleCredentials: [CompatibleCredential]
  public let transport: PresentationTransport
  public let origin: String?

  public let hasVerifiedQuery: Bool

  public var isCheckApp: Bool {
    authorizationRequestJWS.payload.clientIdentifier.isVerifierAttestation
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
    authorizationRequest.verifierDisplays.map { display in
      VerifierDisplay(
        name: display.name,
        locale: display.locale,
        logo: display.logo,
        isCheckApp: isCheckApp,
        actorCompliance: actorCompliance)
    }
  }

  func getPreferredVerifierDisplay(considering languageCodes: [UserLanguageCode]) -> VerifierDisplay {
    let display = authorizationRequest.preferredVerifierDisplay(considering: languageCodes)
    return VerifierDisplay(name: display.name, logo: display.logo, isCheckApp: isCheckApp, actorCompliance: actorCompliance)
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
    actorCompliance: ActorCompliance,
    nonComplianceStatement: Data? = nil,
    transport: PresentationTransport = .network,
    origin: String? = nil)
  {
    self.init(
      authorizationRequestJWS: authorizationRequestJWS,
      compatibleCredentials: compatibleCredentials,
      hasVerifiedQuery: !authorizationRequestJWS.payload.verificationQueryPublicStatements.isEmpty,
      transport: transport,
      origin: origin)
    self.actorCompliance = actorCompliance
    self.nonComplianceStatement = nonComplianceStatement
  }

  // MARK: Internal

  enum Mock {
    static let vcSdJwtSample = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.sample, compatibleCredentials: [CompatibleCredential.Mock.BIT])
    static let vcSdJwtSampleProximity = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.sampleProximityDcApiJWT, compatibleCredentials: [CompatibleCredential.Mock.BIT], transport: .proximity)
    static let sampleWithoutVerifiedQuery = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.sampleWithoutVerifiedQuery, compatibleCredentials: CompatibleCredential.Mock.array, hasVerifiedQuery: false)
    static let vcSdJwtWithoutVerifiedQuery = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.identityTrustedWithoutVerifiedQuery, compatibleCredentials: [CompatibleCredential.Mock.BIT], hasVerifiedQuery: false)
  }
}
#endif
