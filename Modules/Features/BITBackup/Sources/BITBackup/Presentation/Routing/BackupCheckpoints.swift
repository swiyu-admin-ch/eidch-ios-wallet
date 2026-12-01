import NavigatorUI

public struct BackupCheckpoints: NavigationCheckpoints {

  public static var backup: NavigationCheckpoint<Void> {
    checkpoint()
  }
}
