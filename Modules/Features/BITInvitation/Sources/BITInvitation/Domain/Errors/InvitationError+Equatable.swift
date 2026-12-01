import BITOpenID

extension InvitationError: Equatable {

  public static func == (lhs: InvitationError, rhs: InvitationError) -> Bool {
    switch (lhs, rhs) {
    case (.expiredAuthorizationRequest, .expiredAuthorizationRequest),
         (.expiredInvitation, .expiredInvitation),
         (.invalidQRCode, .invalidQRCode),
         (.invalidRedirectUri, .invalidRedirectUri),
         (.noConnection, .noConnection),
         (.notFoundAuthorizationRequest, .notFoundAuthorizationRequest),
         (.unauthorizedIssuance, .unauthorizedIssuance),
         (.unknownIssuer, .unknownIssuer),
         (.unknownRegistry, .unknownRegistry),
         (.unverifiedActor, .unverifiedActor),
         (.validationFailed, .validationFailed):
      true
    case (.oAuth(let lhsError), .oAuth(let rhsError)):
      lhsError == rhsError
    case (.credentialRequest(let lhsError), .credentialRequest(let rhsError)):
      lhsError == rhsError
    case (.invalidAuthorizationRequest(let lhsErrorCode), .invalidAuthorizationRequest(let rhsErrorCode)):
      lhsErrorCode == rhsErrorCode
    case (.invalidTransactionCode(let lhsErrorCode), .invalidTransactionCode(let rhsErrorCode)):
      lhsErrorCode == rhsErrorCode
    case (.transactionDataNotSupported(let lhsErrorCode), .transactionDataNotSupported(let rhsErrorCode)):
      lhsErrorCode == rhsErrorCode
    default:
      false
    }
  }
}
