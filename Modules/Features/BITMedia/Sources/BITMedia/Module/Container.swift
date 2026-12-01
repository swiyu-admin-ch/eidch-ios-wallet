import FactoryKit

extension Container {

  public var mediaRepository: Factory<MediaRepositoryProtocol> {
    self { MediaRepository() }
  }

}
