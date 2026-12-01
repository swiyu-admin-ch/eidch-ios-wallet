import Foundation

public struct NonComplianceActorDisplay: Hashable, Sendable {

  // MARK: Lifecycle

  public init(name: String?, image: Data?) {
    self.name = name
    self.image = image
  }

  // MARK: Internal

  let name: String?
  let image: Data?
}
