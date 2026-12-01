import BITActivity
import BITOpenID
import Foundation

// MARK: - NonComplianceReportBody

struct NonComplianceReportBody: Encodable {

  // MARK: Lifecycle

  init(_ report: NonComplianceReport, language: String?, metadata: Metadata) {
    type = report.type
    description = report.description
    context = report.context
    email = report.email
    self.language = language
    self.metadata = metadata
  }

  // MARK: Internal

  // MARK: - Metadata

  enum Metadata: Encodable {
    case verifier(VerifierMetadata)
    case issuer(IssuerMetadata)

    func encode(to encoder: Encoder) throws {
      switch self {
      case .verifier(let metadata): try metadata.encode(to: encoder)
      case .issuer(let metadata): try metadata.encode(to: encoder)
      }
    }
  }

  // MARK: - VerifierMetadata

  struct VerifierMetadata: Encodable, Equatable {

    // MARK: Lifecycle

    init(_ evidence: PresentationActivityEvidence, authorizationRequest: AuthorizationRequest?) {
      verifierDid = authorizationRequest?.clientIdentifier.clientId
      verifierUrl = authorizationRequest?.responseUri?.absoluteString
      presentationActionCreatedAt = evidence.createdAt
      presentedCredentialIssuerDid = evidence.presentedCredentialIssuerDid
      authorizationRequestJwt = evidence.authorizationRequestJwt
    }

    // MARK: Internal

    enum CodingKeys: String, CodingKey {
      case verifierDid = "verifier_did"
      case verifierUrl = "verifier_url"
      case presentationActionCreatedAt = "presentation_action_created_at"
      case presentedCredentialIssuerDid = "presented_credential_issuer_did"
      case authorizationRequestJwt = "presentation_request_jwt"
    }

    let verifierDid: String?
    let verifierUrl: String?
    let presentationActionCreatedAt: Date?
    let presentedCredentialIssuerDid: String?
    let authorizationRequestJwt: String?

  }

  // MARK: - IssuerMetadata

  struct IssuerMetadata: Encodable, Equatable {

    // MARK: Lifecycle

    init(_ evidence: NonComplianceIssuerEvidence, for type: NonComplianceReportType) {
      issuerDid = evidence.issuerDid
      issuerUrl = evidence.issuerUrl
      issuanceCreatedAt = evidence.createdAt
      signedMetadataJwt = evidence.signedMetadataJwt
      ocaBundle = evidence.ocaBundle
      vcIssued = type.transmitsIssuedCredential ? evidence.issuedCredential : nil
    }

    // MARK: Internal

    enum CodingKeys: String, CodingKey {
      case issuerDid = "issuer_did"
      case issuerUrl = "issuer_url"
      case issuanceCreatedAt = "issuance_created_at"
      case signedMetadataJwt = "signed_metadata_jwt"
      case ocaBundle = "oca_bundle"
      case vcIssued = "vc_issued"
    }

    let issuerDid: String?
    let issuerUrl: String?
    let issuanceCreatedAt: Date?
    let signedMetadataJwt: String?
    let ocaBundle: String?
    let vcIssued: String?

  }

  let type: NonComplianceReportType
  let description: String
  let context: String
  let email: String
  let language: String?
  let metadata: Metadata
}
