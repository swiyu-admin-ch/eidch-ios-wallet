import BITEIDRequestShared

// MARK: - DocumentSelection

public enum DocumentSelection: Hashable, Sendable {
  case passport
  case identityCard
  case euEftaResidentPermit
  case nonEuEftaResidentPermit
  case legitimationCard
}

extension DocumentSelection {

  var identityType: IdentityType {
    switch self {
    case .passport: .passport
    case .identityCard: .identityCard
    case .euEftaResidentPermit,
         .legitimationCard,
         .nonEuEftaResidentPermit: .foreignerPermit
    }
  }

  var nfcCapability: IdDocumentNFCCapability {
    switch self {
    case .passport: .always
    case .identityCard,
         .nonEuEftaResidentPermit: .maybe
    case .euEftaResidentPermit,
         .legitimationCard: .never
    }
  }

  var isPassportBypassAvailable: Bool {
    self == .identityCard
  }
}
