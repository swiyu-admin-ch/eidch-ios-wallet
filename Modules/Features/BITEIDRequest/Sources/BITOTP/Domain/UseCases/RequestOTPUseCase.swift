import FactoryKit
import Spyable

// MARK: - RequestOTPUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol RequestOTPUseCaseProtocol: Sendable {
  func callAsFunction(email: String) async throws
}

// MARK: - RequestOTPUseCase

struct RequestOTPUseCase: RequestOTPUseCaseProtocol {
  func callAsFunction(email: String) async throws {
    try await repository.requestOTP(email: email)
  }

  @Injected(\.otpRequestRepository) private var repository
}
