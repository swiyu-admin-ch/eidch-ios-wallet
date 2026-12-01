import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol OTPEnabledRepositoryProtocol {
  func set(_ enabled: Bool)
  func get() -> Bool
}
