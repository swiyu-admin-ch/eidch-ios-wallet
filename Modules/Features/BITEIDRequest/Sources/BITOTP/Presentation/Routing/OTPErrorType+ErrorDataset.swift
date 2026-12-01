import BITEIDRequest
import BITL10n
import BITTheming
import Foundation
import NavigatorUI
import UIKit

@MainActor
extension OTPErrorType {

  // MARK: Internal

  var errorDataset: ErrorDataset {
    switch self {
    case .clientAttestation(let error):
      EIDRequestErrorType.clientAttestation(error).errorDataset
    case .retry(let error, let action):
      EIDRequestErrorType.retry(error, action).errorDataset
    case .unavailable(let error):
      ErrorDataset([
        .hero(.image(Assets.waiting.swiftUIImage)),
        .title(L10n.tkEidRequestOtpUnavailableTitle),
        .body(L10n.tkEidRequestOtpUnavailableBody),
        .captionButton(L10n.tkEidRequestOtpUnavailableLinkText) {
          Self.openLink(L10n.tkEidRequestOtpUnavailableLinkValue)
        },
        .captionErrorCode(error),
      ], actions: [
        .primary(L10n.tkEidRequestOtpUnavailablePrimaryButton) { navigator in
          navigator.dismiss()
        },
      ])
    case .tooManyAttempts(let error):
      ErrorDataset([
        .hero(.image(ThemingAssets.closeCircle.swiftUIImage)),
        .title(L10n.tkEidRequestOtpTooManyAttemptsTitle),
        .body(L10n.tkEidRequestOtpTooManyAttemptsBodyPrimary),
        .caption(L10n.tkEidRequestOtpTooManyAttemptsBodySecondary),
        .captionErrorCode(error),
      ], actions: [
        .primary(L10n.tkGlobalBack) { navigator in
          navigator.returnToCheckpointSafely(OTPCheckpoints.email)
        },
      ])
    }
  }

  // MARK: Private

  private static func openLink(_ link: String) {
    guard let url = URL(string: link) else { return }
    UIApplication.shared.open(url)
  }
}
