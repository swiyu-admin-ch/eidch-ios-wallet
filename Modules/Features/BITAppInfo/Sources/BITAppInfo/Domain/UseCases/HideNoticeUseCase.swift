import FactoryKit
import Foundation
import Spyable

// MARK: - HideNoticeUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol HideNoticeUseCaseProtocol: Sendable {
  func callAsFunction(_ id: String) async throws
}

// MARK: - HideNoticeUseCase

struct HideNoticeUseCase: HideNoticeUseCaseProtocol {

  func callAsFunction(_ id: String) async throws {
    try await noticeRepository.hide(id)
  }

  @Injected(\.noticeRepository) private var noticeRepository
}
