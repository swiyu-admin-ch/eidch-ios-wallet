import BITCredential
import BITPresentation

enum InvitationProcessingResult {
  case credentialOffer(CredentialIssuanceContext)
  case presentation(AuthorizationRequestContext)
  case bluetoothPermissionRequired
}
