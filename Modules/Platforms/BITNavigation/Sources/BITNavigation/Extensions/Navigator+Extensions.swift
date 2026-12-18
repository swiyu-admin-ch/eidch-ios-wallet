import NavigatorUI

@MainActor
extension Navigator {

  public func returnToCheckpointSafely<T: Hashable>(_ checkpoint: NavigationCheckpoint<T>, value: T) {
    returnToCheckpoint(checkpoint, value: value)
    if parent?.canReturnToCheckpoint(checkpoint) == true {
      dismiss()
    }
  }

  public func returnToCheckpointSafely(_ checkpoint: NavigationCheckpoint<some Any>) {
    returnToCheckpoint(checkpoint)
    if parent?.canReturnToCheckpoint(checkpoint) == true {
      dismiss()
    }
  }

  public func dismiss(sending state: HomeCheckpointsState) {
    send(state)
    dismiss()
  }
}
