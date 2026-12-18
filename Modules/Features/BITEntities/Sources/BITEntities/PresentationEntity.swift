import BITCore
import FactoryKit
import Foundation
import RealmSwift

// MARK: - PresentationEntity

public class PresentationEntity: Object {

  public enum State: String, PersistableEnum, Sendable {
    case declined
    case accepted
  }

  @Persisted(primaryKey: true) public var id: UUID
  @Persisted public var verifierDid: String
  @Persisted public var state = State.accepted
  @Persisted public var createdAt = Date()

  @Persisted public var batchItems = List<BatchItemPresentationEntity>()
  @Persisted public var media = List<MediaEntity>()
}

extension PresentationEntity {

  public convenience init(id: UUID = UUID(), verifierDid: String, state: State) {
    self.init()
    self.id = id
    self.verifierDid = verifierDid
    self.state = state
    createdAt = Container.shared.currentDate()
  }
}
