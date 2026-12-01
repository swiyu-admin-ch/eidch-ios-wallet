struct EIDRequestErrorResponse: Codable {

  struct Error: Codable {

    // MARK: Lifecycle

    init(code: Code?, status: Int, message: String = "") {
      self.code = code
      self.status = status
    }

    // MARK: Internal

    enum Code: String, Codable {
      case invalidClientAttestation = "InvalidClientAttestation"
      case invalidKeyAttestation = "InvalidKeyAttestation"
      case insufficientKeyStorageResistance = "InsufficientKeyStorageResistance"
      case invalidState = "AntragInWrongStateException"
      case notFound = "NoResourceFoundException"
      case legalRepresentantNotRequired = "LegalRepresentantNotRequiredException"
      case nonMatchingClientAttestation = "NonMatchingClientAttestation"
      case noChipDocument = "NoEMRTDException"
    }

    let code: Code?

    // MARK: Private

    private let status: Int
  }

  let errors: [Error]
}
