import BITL10n
import FactoryKit

@MainActor
public class WalletPairingStateViewModel: RequestCaseStateBaseViewModel {

  var notificationTitle: String {
    L10n.tkEidRequestNotificationWalletPairingPrimary
  }

  var notificationContent: String {
    L10n.tkEidRequestNotificationWalletPairingSecondary
  }

  var primaryActionLabel: String {
    L10n.tkEidRequestNotificationWalletPairingButton
  }

  func primaryAction() {
    delegate?.didTapWalletPairing(caseId: id)
  }

}
