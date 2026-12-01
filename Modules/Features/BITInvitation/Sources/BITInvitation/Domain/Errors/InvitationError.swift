import BITOpenID

public enum InvitationError: Error {
  /// network
  case noConnection
  case oAuth(OpenID4VCIRepositoryError)

  /// credential
  case expiredInvitation
  case unknownIssuer
  case validationFailed
  case unverifiedActor
  case unknownRegistry
  case unauthorizedIssuance
  case invalidQRCode(_ underlyingError: Error? = nil)
  case credentialRequest(OpenID4VCIRepositoryError)
  case invalidTransactionCode(String)

  /// presentation
  case invalidAuthorizationRequest(String)
  case transactionDataNotSupported(String)
  case invalidRedirectUri
  case notFoundAuthorizationRequest
  case expiredAuthorizationRequest
}
