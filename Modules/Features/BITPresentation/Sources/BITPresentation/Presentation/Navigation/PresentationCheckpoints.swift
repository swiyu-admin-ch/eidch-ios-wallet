import NavigatorUI

public struct PresentationCheckpoints: NavigationCheckpoints {

  public static var didFinish: NavigationCheckpoint<PresentationResult> {
    checkpoint()
  }
}
