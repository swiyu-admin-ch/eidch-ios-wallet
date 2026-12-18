import BITCore
import FactoryKit
import Foundation

// MARK: - SwissProfile

public struct SwissProfile: Changeable, Codable, Sendable {

  // MARK: Lifecycle

  public init(type: ProfileType, version: String, status: SwissProfile.Status) {
    self.type = type
    self.version = version
    self.status = status
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)

    type = try container.decode(ProfileType.self, forKey: .type)
    version = try container.decode(String.self, forKey: .version)
    let renewalAttemptInterval = try container.decodeIfPresent(TimeInterval.self, forKey: .renewalAttemptInterval)
    let statusKind = try container.decode(Status.Kind.self, forKey: .status)
    status = SwissProfile.Status(kind: statusKind, renewalAttemptInterval: renewalAttemptInterval)
  }

  // MARK: Public

  public enum ProfileType: String, Codable, CaseIterable, Sendable {
    case anchor = "swiss-profile-anchor"
    case issuance = "swiss-profile-issuance"
    case portability = "swiss-profile-portability"
    case proximity = "swiss-profile-proximity"
    case trust = "swiss-profile-trust"
    case verifiableCredential = "swiss-profile-vc"
    case verification = "swiss-profile-verification"
  }

  public struct Status: Sendable, Equatable, Comparable {

    // MARK: Lifecycle

    public init(kind: Kind, renewalAttemptInterval: TimeInterval? = nil) {
      self.kind = kind
      self.renewalAttemptInterval = renewalAttemptInterval
    }

    // MARK: Public

    public enum Kind: String, CaseIterable, Codable, Sendable, Comparable {
      case current
      case deprecated
      case sunset
      case endOfLife = "eol"

      // MARK: Public

      public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.sortOrder < rhs.sortOrder
      }

      // MARK: Internal

      var defaultAttemptInterval: TimeInterval {
        switch self {
        case .current: .days(7)
        case .deprecated: .days(5)
        case .sunset: .days(2)
        case .endOfLife: .days(1)
        }
      }

      // MARK: Fileprivate

      fileprivate var sortOrder: Int {
        switch self {
        case .current: 3
        case .deprecated: 2
        case .sunset: 1
        case .endOfLife: 0
        }
      }

    }

    public let kind: Kind
    public let renewalAttemptInterval: TimeInterval?

    public var attemptInterval: TimeInterval {
      // for REF only, we added the possibility to override the hard-coded intervals to enable automated testing and run them for regression tests
      if Container.shared.isVcMigrationTestingEnabled() {
        return renewalAttemptInterval ?? kind.defaultAttemptInterval
      }
      return kind.defaultAttemptInterval
    }

    public static func < (lhs: Status, rhs: Status) -> Bool {
      lhs.kind < rhs.kind
    }
  }

  public var type: ProfileType
  public var status: Status
  public var version: String

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)

    try container.encode(type, forKey: .type)
    try container.encode(version, forKey: .version)
    try container.encode(status.renewalAttemptInterval, forKey: .renewalAttemptInterval)
    try container.encode(status.kind, forKey: .status)
  }

  // MARK: Fileprivate

  fileprivate enum CodingKeys: String, CodingKey {
    case type = "profile"
    case status
    case version
    case renewalAttemptInterval = "renewal_attempt_interval"
  }
}

#if DEBUG
extension SwissProfile.Status.Kind {
  var status: SwissProfile.Status {
    SwissProfile.Status(kind: self)
  }
}

#endif
