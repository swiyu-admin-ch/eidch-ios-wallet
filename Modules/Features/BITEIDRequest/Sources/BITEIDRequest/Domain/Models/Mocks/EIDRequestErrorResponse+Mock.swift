#if DEBUG
import Foundation
@testable import BITCore

extension EIDRequestErrorResponse: Mockable {
  struct Mock {
    static let clientAttestationSample = sample(code: .invalidClientAttestation, status: 422)
    static let keyAttestationSample = sample(code: .invalidKeyAttestation, status: 422)
    static let insuffisanceResistanceSample = sample(code: .insufficientKeyStorageResistance, status: 422)
    static let nonMatchingClientAttestationSample = sample(code: .nonMatchingClientAttestation, status: 422)
    static let legalRepresentantNotRequiredSample = sample(code: .legalRepresentantNotRequired, status: 400)
    static let noEMRTDSample = sample(code: .noChipDocument, status: 422)

    private static func sample(code: EIDRequestErrorResponse.Error.Code, status: Int) -> EIDRequestErrorResponse {
      EIDRequestErrorResponse(errors: [ EIDRequestErrorResponse.Error( code: code, status: status)])
    }
  }
}
#endif
