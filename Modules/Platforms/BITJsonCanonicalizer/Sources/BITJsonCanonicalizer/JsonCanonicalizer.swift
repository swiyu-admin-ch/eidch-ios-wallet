import BITCore
import Foundation
import Spyable

// MARK: - JsonCanonicalizerError

public enum JsonCanonicalizerError: AppError {
  case invalidJsonInput(Error)
  case infiniteNumberNotPermitted
  case unsupportedType

  // MARK: Public

  public var code: String {
    switch self {
    case .unsupportedType: "JC000"
    case .invalidJsonInput: "JC400"
    case .infiniteNumberNotPermitted: "JC401"
    }
  }

  public var failureReason: String? {
    switch self {
    case .unsupportedType: "JSON canonicalizer encountered an unsupported type"
    case .invalidJsonInput(let error): "JSON canonicalizer received ivalid JSON: \(error.localizedDescription)"
    case .infiniteNumberNotPermitted: "JSON canonicalizer encountered an infinite number"
    }
  }

  public static func == (lhs: JsonCanonicalizerError, rhs: JsonCanonicalizerError) -> Bool {
    switch (lhs, rhs) {
    case (.unsupportedType, .unsupportedType): true
    case (.invalidJsonInput, .invalidJsonInput): true
    case (.infiniteNumberNotPermitted, .infiniteNumberNotPermitted): true
    default: false
    }
  }
}

// MARK: - JsonCanonicalizerProtocol

/// Protocol for JSON canonicalization according to RFC-8785
/// https://www.rfc-editor.org/rfc/rfc8785.html
@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol JsonCanonicalizerProtocol: Sendable {
  func canonicalize(data: Data) throws -> Data
  func canonicalize(jsonString: String) throws -> Data
  func canonicalizeToString(_ jsonString: String) throws -> String
}

extension JsonCanonicalizerProtocol {
  public func canonicalize(jsonString: String) throws -> Data {
    let data = Data(jsonString.utf8)
    return try canonicalize(data: data)
  }

  public func canonicalizeToString(_ jsonString: String) throws -> String {
    let data = try canonicalize(jsonString: jsonString)
    return String(decoding: data, as: UTF8.self)
  }
}

// MARK: - JsonCanonicalizer

public struct JsonCanonicalizer: JsonCanonicalizerProtocol {

  // MARK: Lifecycle

  public init() {}

  // MARK: Public

  // MARK: - Public Methods

  public func canonicalize(data: Data) throws -> Data {
    var jsonObject: Any

    do {
      jsonObject = try JSONSerialization.jsonObject(with: data, options: [.allowFragments])
    } catch {
      throw JsonCanonicalizerError.invalidJsonInput(error)
    }

    let canonicalJsonString = try canonicalizeValue(jsonObject)
    return Data(canonicalJsonString.utf8)
  }

  // MARK: Internal

  // MARK: - Private Methods

  /// Generates canonical JSON for any value
  func canonicalizeValue(_ value: Any) throws -> String {
    switch value {
    case let dict as [String: Any]:
      return try canonicalizeDictionary(dict)
    case let array as [Any]:
      return try canonicalizeArray(array)
    case let number as NSNumber:
      return try canonicalizeNumber(number)
    case let string as String:
      return try canonicalizeString(string)
    case is NSNull:
      return "null"
    default:
      throw JsonCanonicalizerError.unsupportedType
    }
  }

}
