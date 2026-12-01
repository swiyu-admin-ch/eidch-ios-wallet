import BITCore
import Foundation

// MARK: - MRZError

enum MRZError: AppError {
  case malformed(reason: String)
  case invalidLineCount(actual: Int)

  // MARK: Internal

  var code: String {
    switch self {
    case .malformed: "MR400"
    case .invalidLineCount: "MR401"
    }
  }

  var failureReason: String? {
    switch self {
    case .malformed(let reason): "MRZ is malformed, reason: \(reason)"
    case .invalidLineCount(let count): "MRZ has an invalid line count: \(count)"
    }
  }

  static func == (lhs: MRZError, rhs: MRZError) -> Bool {
    switch (lhs, rhs) {
    case (.malformed, .malformed): true
    case (.invalidLineCount, .invalidLineCount): true
    default: false
    }
  }
}

// MARK: - MRZ

public struct MRZ: Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  init(values: [String]) throws {
    let processedValues = Self.processRawValues(values)
    try Self.validate(processedValues)

    self.values = processedValues
  }

  // MARK: Internal

  var values: [String]

  // MARK: Private

  private static func processRawValues(_ values: [String]) -> [String] {
    values.map { $0.replacingOccurrences(of: "*", with: "<") }
  }

  private static func validate(_ values: [String]) throws {
    guard [2, 3].contains(values.count) else {
      throw MRZError.invalidLineCount(actual: values.count)
    }

    for (index, value) in values.enumerated() {
      if value.isEmpty {
        throw MRZError.malformed(reason: "Line \(index + 1) is empty")
      }
    }
  }
}

// MARK: CustomStringConvertible

extension MRZ: CustomStringConvertible {
  public var description: String {
    values.joined(separator: "\n")
  }
}
