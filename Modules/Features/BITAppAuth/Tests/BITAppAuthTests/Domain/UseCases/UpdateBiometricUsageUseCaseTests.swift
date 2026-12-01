import FactoryKit
import FactoryTesting
import Testing
@testable import BITAppAuth

@Suite(.container)
struct UpdateBiometricUsageUseCaseTests {

  // MARK: Lifecycle

  init() {
    let biometricRepository = BiometricRepositoryProtocolSpy()
    Container.shared.biometricRepository.register { biometricRepository }

    self.biometricRepository = biometricRepository
    useCase = UpdateBiometricUsageUseCase()
  }

  // MARK: Internal

  @Test(arguments: [BiometricUsage.enabled, .disabled])
  func callAsFunction_persistsUsage(_ usage: BiometricUsage) {
    useCase(usage)

    #expect(biometricRepository.setBiometricUsageReceivedUsage == usage)
    #expect(biometricRepository.setBiometricUsageCallsCount == 1)
  }

  // MARK: Private

  private let biometricRepository: BiometricRepositoryProtocolSpy
  private let useCase: UpdateBiometricUsageUseCase
}
