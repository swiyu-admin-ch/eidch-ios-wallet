import Spyable

// MARK: - PinCodeSecretStoreProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol PinCodeSecretStoreProtocol {
  @discardableResult
  func createPinCodeSecretMaterial() throws -> PinCodeSecretMaterial
  func getPinCodeSecretMaterial() throws -> PinCodeSecretMaterial
}
