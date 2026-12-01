import FactoryKit

extension Container {

  public var qrCodeGenerator: Factory<QRCodeGeneratorProtocol> {
    self { QRCodeGenerator() }
  }

}
