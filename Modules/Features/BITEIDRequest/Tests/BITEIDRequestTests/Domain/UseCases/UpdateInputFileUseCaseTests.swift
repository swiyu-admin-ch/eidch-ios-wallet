import FactoryKit
import FactoryTesting
import Testing
@testable import BITAppInfo
@testable import BITEIDRequest

@MainActor
@Suite(.container)
struct UpdateInputFileUseCaseTests {

  // MARK: Lifecycle

  init() {
    let deviceInfoProvider = DeviceInfoProviderProtocolSpy()
    deviceInfoProvider.modelDescription = "iPhone 99"
    Container.shared.deviceInfoProvider.register { deviceInfoProvider }
    useCase = UpdateInputFileUseCase()
  }

  // MARK: Internal

  @Test
  func callAsFunction_withoutBundledInputFile_throwsCannotFindInputFile() {
    #expect(throws: UpdateInputFileUseCaseError.cannotFindInputFile) {
      try useCase()
    }
  }

  // MARK: Private

  private let useCase: UpdateInputFileUseCase
}
