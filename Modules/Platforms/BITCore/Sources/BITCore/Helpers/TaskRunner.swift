import Foundation

// MARK: - TaskRunner

@MainActor
public final class TaskRunner {

  // MARK: Lifecycle

  public init() {}

  // MARK: Public

  public enum State {
    case idle
    case running
    case finished
  }

  public private(set) var state = State.idle

  public func run(_ operation: @escaping @MainActor () async -> Void) async {
    cancel()
    let task = Task {
      guard !Task.isCancelled else { return }
      await operation()
      guard !Task.isCancelled else { return }
      state = .finished
    }
    self.task = task
    state = .running
    await task.value
  }

  public func cancel() {
    guard state == .running else { return }
    task?.cancel()
    task = nil
    state = .idle
  }

  // MARK: Private

  private var task: Task<Void, Never>?
}
