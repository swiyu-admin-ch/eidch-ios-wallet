import BITCore
import Foundation
@testable import BITOpenID

extension IdentityTrustStatementJWT.Mock {

  static let entityNames = ["de-CH": "de-CH entityName", "en": "EN entityName"]
  static let issuerKeyIdentifier = "did:tdw:QmVxp7q4pFKRp8zf7KftJBRroNRF6dVzHns3Sq7EdjxQep:identifier-reg.trust-infra.swiyu.admin.ch:api:v1:did:9f94645c-2b23-4f7d-9c8c-21c77e9995a5#key-1"

  static var entityNamesJws: String {
    let header = #"{"alg":"ES256","kid":"\#(issuerKeyIdentifier)","typ":"swiyu-identity-trust-statement+jwt"}"#
    let payload = #"{"sub":"subject","jti":"00000000-0000-0000-0000-000000000001","iat":1742453211,"exp":2209014000,"status":{"status_list":{"uri":"status_list_uri","idx":30}},"is_state_actor":true,"entity_name#de-CH":"de-CH entityName","entity_name#en":"EN entityName"}"#
    return [header, payload, "signature"].map { Data($0.utf8).base64URLEncodedString() }.joined(separator: ".")
  }
}
