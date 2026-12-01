#if DEBUG
import Foundation

extension AppErrorEvent: Mockable {
  public enum Mock {
    nonisolated(unsafe) public static let testError = AppErrorEvent(from: TestingAppError.error, codePrefix: "PP")
  }
}

private enum TestingAppError: String, AppError {
  case error = "XY123"
}

#endif
