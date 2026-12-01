import Foundation

// MARK: - CredentialOffer

public struct CredentialOffer: Codable, Hashable, Sendable {
  public let issuer: URL
  public let grants: Grants
  public let credentialConfigurationIds: [String]

  public var preAuthorizedCode: String {
    grants.urn.preAuthorizedCode
  }

  public var transactionCode: TransactionCode? {
    grants.urn.transactionCode
  }

  enum CodingKeys: String, CodingKey {
    case issuer = "credential_issuer"
    case grants
    case credentialConfigurationIds = "credential_configuration_ids"
  }
}

// MARK: - Grants

public struct Grants: Codable, Hashable, Sendable {
  public let urn: Urn

  enum CodingKeys: String, CodingKey {
    case urn = "urn:ietf:params:oauth:grant-type:pre-authorized_code"
  }
}

// MARK: - Urn

public struct Urn: Codable, Hashable, Sendable {
  public let preAuthorizedCode: String
  public let transactionCode: TransactionCode?

  enum CodingKeys: String, CodingKey {
    case preAuthorizedCode = "pre-authorized_code"
    case transactionCode = "tx_code"
  }
}

// MARK: - TransactionCode

public struct TransactionCode: Codable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(length: Int? = nil, inputMode: InputMode = .numeric, description: String? = nil) {
    self.length = length
    self.inputMode = inputMode
    self.description = description
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    length = try container.decodeIfPresent(Int.self, forKey: .length)
    inputMode = try container.decodeIfPresent(String.self, forKey: .inputMode).map { InputMode(rawValue: $0) ?? .text } ?? .numeric
    description = try container.decodeIfPresent(String.self, forKey: .description)
  }

  // MARK: Public

  public enum InputMode: String, Codable, Sendable {
    case numeric
    case text
  }

  public let length: Int?
  public let inputMode: InputMode
  public let description: String?

  // MARK: Internal

  enum CodingKeys: String, CodingKey {
    case length
    case inputMode = "input_mode"
    case description
  }
}
