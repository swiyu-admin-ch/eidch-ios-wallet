import BITCore
import BITCredentialShared
import Foundation
@testable import BITCredential
@testable import BITOpenID

extension CredentialIssuerMetadata.Mock {

  // MARK: Internal

  static let sampleConfigurationId = "sample-credential"
  static let sampleIssuerNames = ["issuer name (de-CH)", "issuer name (en-US)"]
  static let sampleStatementEntityNames = ["de-CH entityName", "EN entityName", "fr-CH entityName", "RM entityName"]
  static let sampleCredentialNames = ["name (de-CH)", "name (en-US)"]

  static func sampleDataWithoutStatement() throws -> Data {
    var object = try jsonObject(sampleData)
    object.removeValue(forKey: "credential_issuer_identity_trust_statement")
    return try JSONSerialization.data(withJSONObject: object)
  }

  static func sampleData(renamingCredentialTo name: String) throws -> Data {
    var object = try jsonObject(sampleData)
    var configurations = object["credential_configurations_supported"] as? [String: Any] ?? [:]
    var configuration = configurations[sampleConfigurationId] as? [String: Any] ?? [:]
    var credentialMetadata = configuration["credential_metadata"] as? [String: Any] ?? [:]
    let displays = credentialMetadata["display"] as? [[String: Any]] ?? []
    credentialMetadata["display"] = displays.map { display in display.merging(["name": name]) { $1 } }
    configuration["credential_metadata"] = credentialMetadata
    configurations[sampleConfigurationId] = configuration
    object["credential_configurations_supported"] = configurations
    return try JSONSerialization.data(withJSONObject: object)
  }

  static func sampleDataWithTwoConfigurations(matchingVct vct: String) throws -> Data {
    var object = try jsonObject(sampleData)
    var configurations = object["credential_configurations_supported"] as? [String: Any] ?? [:]
    let configuration = configurations[sampleConfigurationId] as? [String: Any] ?? [:]
    configurations[sampleConfigurationId] = configuration.merging(["vct": vct]) { $1 }
    configurations["other-credential"] = configuration.merging(["vct": "other-vct"]) { $1 }
    object["credential_configurations_supported"] = configurations
    return try JSONSerialization.data(withJSONObject: object)
  }

  static func jwtPayload(from metadata: Data) throws -> Data {
    var object = try jsonObject(metadata)
    object["sub"] = "subject"
    object["iat"] = 1_742_453_211
    return try JSONSerialization.data(withJSONObject: object)
  }

  static func jws(from metadata: Data) throws -> Data {
    let header = Data(#"{"alg":"ES256","typ":"openidvci-issuer-metadata+jwt"}"#.utf8)
    let segments = try [header, jwtPayload(from: metadata), Data("signature".utf8)].map { $0.base64URLEncodedString() }
    return Data(segments.joined(separator: ".").utf8)
  }

  // MARK: Private

  private static func jsonObject(_ data: Data) throws -> [String: Any] {
    try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
  }
}

extension CredentialMedia {
  static func mock(_ data: Data, mimeType: String, kind: Kind = .issuerMetadata) -> CredentialMedia {
    CredentialMedia(kind: kind, mimeType: mimeType, data: data)
  }
}
