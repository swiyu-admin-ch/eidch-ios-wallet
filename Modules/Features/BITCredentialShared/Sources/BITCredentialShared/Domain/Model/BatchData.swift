public struct BatchData: Codable, Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(batchSize: Int) {
    self.batchSize = batchSize
  }

  // MARK: Public

  public let batchSize: Int
}
