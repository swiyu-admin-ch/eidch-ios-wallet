import FactoryKit
import Spyable

// MARK: - UpdateBiometricUsageUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol UpdateBiometricUsageUseCaseProtocol: Sendable {
  func callAsFunction(_ usage: BiometricUsage)
}

// MARK: - UpdateBiometricUsageUseCase

struct UpdateBiometricUsageUseCase: UpdateBiometricUsageUseCaseProtocol {

  func callAsFunction(_ usage: BiometricUsage) {
    biometricRepository.setBiometricUsage(usage)
  }

  @Injected(\.biometricRepository) private var biometricRepository: BiometricRepositoryProtocol
}
