import BITCore
import BITL10n
import BITTheming

extension ErrorDataset {
  public static func createInvalidRedirectUri(_ errorEvent: AppErrorEvent) -> ErrorDataset {
    ErrorDataset([
      .title(L10n.tkErrorRedirectUriInvalidPrimary),
      .body(L10n.tkErrorRedirectUriInvalidSecondary),
      .captionErrorCode(errorEvent),
    ], errorEvent: errorEvent)
  }
}
