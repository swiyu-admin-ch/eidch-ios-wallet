import BITCrypto
import Foundation
import Testing
@testable import BITActivity

struct CheckAppRequestDetectorTests {

  // MARK: Internal

  @Test
  func callAsFunction_verifierAttestationClientId_isCheckApp() throws {
    #expect(try detector(Self.requestObject(payload: ["client_id": "verifier_attestation:did:example:check-app"])))
  }

  @Test(arguments: ["decentralized_identifier:did:example:verifier", "did:example:verifier"])
  func callAsFunction_decentralizedIdentifierClientId_isNotCheckApp(clientId: String) throws {
    #expect(try !detector(Self.requestObject(payload: ["client_id": clientId])))
  }

  @Test(arguments: ["dc_api", "dc_api.jwt"])
  func callAsFunction_digitalCredentialsResponseModeWithDecentralizedIdentifier_isNotCheckApp(responseMode: String) throws {
    let payload = ["client_id": "decentralized_identifier:did:example:verifier", "response_mode": responseMode]

    #expect(try !detector(Self.requestObject(payload: payload)))
  }

  @Test(arguments: [["response_mode": "dc_api"], ["client_id": "not a client id"], ["client_id": "verifier_attestation:"]])
  func callAsFunction_missingOrInvalidClientId_throws(payload: [String: String]) {
    #expect(throws: CheckAppRequestDetectorError.invalidRequestObject) {
      try detector(Self.requestObject(payload: payload))
    }
  }

  @Test(arguments: ["not a jwt", "header.!!!.signature"])
  func callAsFunction_notAJwt_throws(requestObject: String) {
    #expect(throws: CheckAppRequestDetectorError.invalidRequestObject) {
      try detector(Data(requestObject.utf8))
    }
  }

  // MARK: Private

  private let detector = CheckAppRequestDetector()

  private static func requestObject(payload: [String: String]) throws -> Data {
    let request: [String: Any] = [
      "response_type": "vp_token",
      "response_mode": "direct_post.jwt",
      "response_uri": "https://verifier.example/response",
      "nonce": "nonce",
      "dcql_query": [
        "credentials": [["id": "pid", "format": "vc+sd-jwt", "meta": ["vct_values": ["vct"]], "claims": [["path": ["firstName"]]]]],
      ],
    ].merging(payload) { $1 }
    let header = Data(#"{"alg":"ES256","typ":"oauth-authz-req+jwt"}"#.utf8).base64URLEncodedString()
    let body = try JSONSerialization.data(withJSONObject: request).base64URLEncodedString()
    let signature = Data("signature".utf8).base64URLEncodedString()
    return Data("\(header).\(body).\(signature)".utf8)
  }
}
