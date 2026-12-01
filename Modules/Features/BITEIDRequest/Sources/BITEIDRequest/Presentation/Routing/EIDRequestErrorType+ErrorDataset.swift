import BITAVWrapper
import BITCore
import BITL10n
import BITTheming
import FactoryKit
import NavigatorUI
import SwiftUI
import UIKit

@MainActor
extension EIDRequestErrorType {

  // MARK: Public

  public var errorDataset: ErrorDataset {
    switch self {
    case .retry(let error, let action):
      ErrorDataset(
        [
          .title(L10n.tkErrorGenericPrimary),
          .body(L10n.tkErrorGenericSecondary),
          .captionButton(L10n.tkErrorGenericHelpLinkLabel) {
            Self.openLink(L10n.tkErrorGenericHelpLinkValue)
          },
          .captionErrorCode(error),
        ],
        actions: [.primary(L10n.tkErrorGenericButtonPrimary, action)])
    case .clientAttestation(let error):
      ErrorDataset(
        [
          .title(L10n.tkEidRequestClientAttestationErrorPrimary),
          .body(L10n.tkEidRequestClientAttestationErrorSecondary),
          .captionButton(L10n.tkEidRequestClientAttestationErrorTertiary) {
            Self.openLink(L10n.tkEidRequestClientAttestationErrorHelpLink)
          },
          .captionErrorCode(error),
        ],
        actions: [
          .primary(L10n.tkEidRequestClientAttestationErrorPrimaryButton) { _ in
            Self.openLink(L10n.tkGlobalStoreLink)
          },
          .secondary(L10n.tkEidRequestClientAttestationErrorSecondaryButton) { navigator in
            navigator.dismiss()
          },
        ])
    case .keyAttestation(let error):
      ErrorDataset([
        .title(L10n.tkEidRequestKeyAttestationErrorPrimary),
        .body(L10n.tkEidRequestKeyAttestationErrorSecondary),
        .caption(L10n.tkEidRequestKeyAttestationErrorTertiary),
        .captionErrorCode(error),
      ], actions: [
        .primary(L10n.tkEidRequestKeyAttestationErrorPrimaryButton) { navigator in
          navigator.dismiss()
        },
      ])
    case .attestationService(let error):
      ErrorDataset([
        .title(L10n.tkEidRequestClientAttestationSecurityCheckErrorTitle),
        .body(L10n.tkEidRequestClientAttestationSecurityCheckErrorBody),
        .captionErrorCode(error),
      ], actions: [
        .primary(L10n.tkGlobalClose) { navigator in
          navigator.dismiss()
        },
      ])
    case .invalidPairingCount(let error, let action):
      ErrorDataset(
        [
          .title(L10n.tkErrorGenericPrimary),
          .body(L10n.tkEidRequestWalletPairingInvalidPairingCountErrorSecondary),
          .captionErrorCode(error),
        ],
        actions: [.primary(L10n.tkGlobalClose) { navigator in
          action(navigator)
        }])
    case .critical(let error):
      ErrorDataset(
        [
          .hero(image: error.image),
          .title(error.title),
          .body(error.content),
          .captionErrorCode(AppErrorEvent(from: error)),
        ],
        actions: [
          .primary(L10n.tkGlobalClose, Self.closeAndCleanup(_:)),
        ])
    case .error(let error, let action):
      ErrorDataset(
        [
          .hero(image: error.image),
          .title(error.title),
          .body(error.content),
          .captionErrorCode(AppErrorEvent(from: error)),
        ], actions: [
          .primary(L10n.tkErrorGenericButtonPrimary) { navigator in
            action(navigator)
          },
        ])
    case .nfcScanFailed(let error, let action):
      ErrorDataset(
        [
          .title(L10n.tkEidRequestNfcScanErrorPrimary),
          .body(L10n.tkEidRequestNfcScanErrorSecondary),
          .captionErrorCode(error),
        ],
        actions: [.primary(L10n.tkEidRequestNfcScanErrorButtonRetry, action)])
    case .nfcScanAttemptsExhausted(let error, let action):
      ErrorDataset(
        [
          .title(L10n.eidRequestNfcScanFailedTitle),
          .body(L10n.eidRequestNfcScanFailedBody),
          .captionErrorCode(error),
        ],
        actions: [
          .primary(L10n.tkEidRequestNfcScanErrorButtonRetry, action),
          .secondary(L10n.tkGlobalClose, Self.closeAndCleanup(_:)),
        ])
    case .close(let action, let error):
      ErrorDataset(
        [
          .title(L10n.tkErrorGenericPrimary),
          .body(L10n.tkErrorGenericSecondary),
          .captionButton(L10n.tkErrorGenericHelpLinkLabel) {
            Self.openLink(L10n.tkErrorGenericHelpLinkValue)
          },
          .captionErrorCode(error),
        ],
        actions: [.primary(L10n.tkGlobalClose, action)])
    case .submitFailed(let error):
      ErrorDataset(
        [
          .title(L10n.tkEidRequestSubmitErrorPrimary),
          .body(L10n.tkEidRequestSubmitErrorSecondary),
          .captionButton(L10n.tkEidRequestSubmitErrorTertiary) {
            Self.openLink(L10n.tkEidRequestSubmitErrorTertiaryLink)
          },
          .captionErrorCode(error),
        ],
        actions: [
          .primary(L10n.tkEidRequestSubmitErrorPrimaryButton) { navigator in
            navigator.pop()
          },
        ])
    case .wrongDocument(let error):
      ErrorDataset(
        [
          .title(L10n.tkEidRequestDocumentScanWrongDocumentPrimary),
          .body(L10n.tkEidRequestDocumentScanWrongDocumentSecondary),
          .captionErrorCode(error),
        ],
        actions: [
          .primary(L10n.tkEidRequestDocumentScanWrongDocumentButton) { navigator in
            navigator.returnToCheckpointSafely(EIDRequestCheckpoints.scanDocumentInformation)
          },
        ])
    case .pushPermission(let error, let retryAction, let skipAction):
      ErrorDataset(
        [
          .title(L10n.tkPushNotificationPermissionErrorTitle),
          .body(L10n.tkPushNotificationPermissionErrorBody),
          .captionErrorCode(error),
        ],
        actions: [
          .primary(L10n.tkEidRequestNfcScanErrorButtonRetry, retryAction),
          .secondary(L10n.tkPushNotificationPermissionSecondaryButton, skipAction),
        ])
    }
  }

  // MARK: Private

  private static func openLink(_ link: String) {
    guard let url = URL(string: link) else {
      return
    }

    UIApplication.shared.open(url)
  }

  private static func closeAndCleanup(_ navigator: Navigator) {
    Container.shared.eidRequestFlowCoordinator().cleanup()
    navigator.dismiss()
  }
}

extension AVBeamError {
  fileprivate var image: Image {
    switch self {
    case .unsupportedCameraResolution:
      Assets.cameraSlash.swiftUIImage
    case .unsupportedVideoConfiguration:
      Assets.videoSlash.swiftUIImage
    case .imageBlurred:
      Assets.blurry.swiftUIImage
    case .reflection:
      Assets.reflections.swiftUIImage
    case .idNoData,
         .idNotDetected,
         .idPageMissing:
      Assets.unknown.swiftUIImage
    case .idMatchingFailed,
         .idNotInList:
      Assets.documentSlash.swiftUIImage
    case .idBadMrzFieldBirthDay,
         .idBadMrzFieldCompositCheckDigit,
         .idBadMrzFieldCountry,
         .idBadMrzFieldDocumentNumber,
         .idBadMrzFieldFirstName,
         .idBadMrzFieldGender,
         .idBadMrzFieldLastName,
         .idBadMrzFieldNationality,
         .idBadMrzFields,
         .mrzNotDetected:
      Assets.scanDocument.swiftUIImage
    case .faceNotRecognized:
      Assets.scanFaceSlash.swiftUIImage
    default:
      ThemingAssets.closeCircle.swiftUIImage
    }
  }
}
