import NavigatorUI

struct InvitationCheckpoints: NavigationCheckpoints {
  static var scanner: NavigationCheckpoint<Void> {
    checkpoint()
  }
}
