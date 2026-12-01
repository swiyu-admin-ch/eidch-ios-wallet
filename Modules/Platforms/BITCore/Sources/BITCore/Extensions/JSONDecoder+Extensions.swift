import Foundation

extension JSONDecoder {

  public convenience init(dateDecodingStrategy: JSONDecoder.DateDecodingStrategy = .iso8601) {
    self.init()
    self.dateDecodingStrategy = dateDecodingStrategy
  }
}

// MARK: - DecodingError + @retroactive Equatable

extension DecodingError: @retroactive Equatable {}

// MARK: - DecodingError + AppError

extension DecodingError: AppError {

  public var code: String {
    switch self {
    case .typeMismatch: "DE000"
    case .valueNotFound: "DE001"
    case .keyNotFound: "DE002"
    case .dataCorrupted: "DE003"
    @unknown default: "DE004"
    }
  }

  public var failureReason: String? {
    switch self {
    case .typeMismatch(let typ, let context): "Type mismatch in JSON decoding: \(typ), context: \(context)"
    case .valueNotFound(let typ, let context): "Value not found during JSON decoding: \(typ), context: \(context)"
    case .keyNotFound(let key, let context): "Key not found during JSON decoding: \(key), context: \(context)"
    case .dataCorrupted(let context): "Data corrupted found during JSON decoding: \(context)"
    @unknown default: "Unknown error during JSON decoding"
    }
  }

  public static func == (lhs: DecodingError, rhs: DecodingError) -> Bool {
    switch (lhs, rhs) {
    case (.dataCorrupted, .dataCorrupted),
         (.keyNotFound, .keyNotFound),
         (.typeMismatch, .typeMismatch),
         (.valueNotFound, .valueNotFound): true
    default: false
    }
  }
}

#if DEBUG
extension JSONDecoder {

  static func decode<D: Decodable>(_ data: Data, dateFormat: JSONDecoder.DateDecodingStrategy = .iso8601) throws -> D {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = dateFormat
    return try decoder.decode(D.self, from: data)
  }

  static func decode<T: Decodable>(from string: String) throws -> T {
    let data = Data(string.utf8)
    return try JSONDecoder().decode(T.self, from: data)
  }
}
#endif
