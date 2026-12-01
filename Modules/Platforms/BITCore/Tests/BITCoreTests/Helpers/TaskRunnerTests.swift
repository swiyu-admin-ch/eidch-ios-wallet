import Testing
@testable import BITCore
@testable import BITTestingCore

// MARK: - TaskRunnerTests

@MainActor
@Suite
struct TaskRunnerTests {

  // MARK: Internal

  @Test
  func withInitialData() {
    #expect(runner.state == .idle)
  }

  @Test
  func run_completes_isFinished() async {
    await runner.run { recorder.runCount += 1 }

    #expect(recorder.runCount == 1)
    #expect(runner.state == .finished)
  }

  @Test(.timeLimit(.minutes(1)))
  func run_whileRunning_isRunning() async {
    let run = startPausedRun()
    await checkpoint.waitUntilPausedTasks(count: 1)

    #expect(runner.state == .running)

    await checkpoint.resumeAll()
    await run.value
    #expect(runner.state == .finished)
  }

  @Test(.timeLimit(.minutes(1)))
  func cancel_whileRunning_cancelsOperationAndIsIdle() async {
    let run = startPausedRun()
    await checkpoint.waitUntilPausedTasks(count: 1)

    runner.cancel()
    #expect(runner.state == .idle)

    await checkpoint.resumeAll()
    await run.value
    #expect(recorder.wasCancelled)
    #expect(runner.state == .idle)
  }

  @Test
  func cancel_afterFinishedRun_staysFinished() async {
    await runner.run {}

    runner.cancel()

    #expect(runner.state == .finished)
  }

  @Test(.timeLimit(.minutes(1)))
  func run_afterCancelledRun_runsAgain() async {
    let run = startPausedRun()
    await checkpoint.waitUntilPausedTasks(count: 1)
    runner.cancel()
    await checkpoint.resumeAll()
    await run.value

    await runner.run { recorder.runCount += 1 }

    #expect(recorder.runCount == 2)
    #expect(runner.state == .finished)
  }

  @Test(.timeLimit(.minutes(1)))
  func run_whileRunning_cancelsPreviousRun() async {
    let firstRun = startPausedRun()
    await checkpoint.waitUntilPausedTasks(count: 1)

    await runner.run {}
    await checkpoint.resumeAll()
    await firstRun.value

    #expect(recorder.wasCancelled)
    #expect(runner.state == .finished)
  }

  // MARK: Private

  private let runner = TaskRunner()
  private let checkpoint = TestCheckpoint()
  private let recorder = Recorder()

  private func startPausedRun() -> Task<Void, Never> {
    Task {
      await runner.run {
        recorder.runCount += 1
        await checkpoint.pause()
        recorder.wasCancelled = Task.isCancelled
      }
    }
  }
}

// MARK: - Recorder

@MainActor
private final class Recorder {
  var runCount = 0
  var wasCancelled = false
}
