import BITAppAttestation
import BITCore
import BITLocalAuthentication
import BITNetworking
import BITVault
import FactoryKit
import Foundation
import Spyable

// MARK: - ValidateDeviceSecurityRequirementsUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol ValidateDeviceSecurityRequirementsUseCaseProtocol: Sendable {
  func callAsFunction(_ context: LAContextProtocol) async throws
}

// MARK: - ValidateDeviceSecurityRequirementsUseCase

/// Verifies device security requirements by ensuring valid client/key attestations
/// and validating them against the backend.
struct ValidateDeviceSecurityRequirementsUseCase: ValidateDeviceSecurityRequirementsUseCaseProtocol {

  // MARK: Internal

  func callAsFunction(_ context: LAContextProtocol) async throws {
    do {
      let clientAttestation = try await clientAttestationRepository.get(using: context)
      let keyPair = try appAttestationKeyRepository.create(for: .key, with: context)
      let requestBody = try KeyAttestationRequestBody(keyPair: keyPair)
      let keyAttestation = try await attestationServiceRepository.fetchKeyAttestation(body: requestBody, clientAttestation: clientAttestation)

      guard await keyAttestationValidator(keyPair: keyPair, with: keyAttestation) else {
        throw ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation
      }
      try await validateAttestationsUseCase.execute(clientAttestation: clientAttestation, keyAttestation: keyAttestation)
    } catch AttestationServiceRepositoryError.invalidClientAttestation, SIDRepositoryError.invalidClientAttestation {
      throw ValidateDeviceSecurityRequirementsUseCaseError.invalidClientAttestation
    } catch AttestationServiceRepositoryError.invalidKeyAttestation, SIDRepositoryError.invalidKeyAttestation {
      throw ValidateDeviceSecurityRequirementsUseCaseError.invalidKeyAttestation
    } catch SIDRepositoryError.insufficientKeyStorageResistance {
      throw ValidateDeviceSecurityRequirementsUseCaseError.insufficientKeyStorageResistance
    } catch AttestationServiceRepositoryError.timeout {
      throw ValidateDeviceSecurityRequirementsUseCaseError.attestationTimeout
    } catch AttestationServiceRepositoryError.serviceDeactivated {
      throw ValidateDeviceSecurityRequirementsUseCaseError.attestationServiceDeactivated
    } catch is NetworkError {
      throw ValidateDeviceSecurityRequirementsUseCaseError.networkError
    } catch {
      throw error
    }
  }

  // MARK: Private

  @Injected(\.clientAttestationRepository) private var clientAttestationRepository: ClientAttestationRepositoryProtocol
  @Injected(\.attestationServiceRepository) private var attestationServiceRepository: AttestationServiceRepositoryProtocol
  @Injected(\.validateAttestationsUseCase) private var validateAttestationsUseCase: ValidateAttestationsUseCaseProtocol
  @Injected(\.appAttestationKeyRepository) private var appAttestationKeyRepository: AppAttestationKeyRepositoryProtocol
  @Injected(\.keyAttestationValidator) private var keyAttestationValidator: KeyAttestationValidatorProtocol
}

// MARK: - ValidateDeviceSecurityRequirementsUseCaseError

enum ValidateDeviceSecurityRequirementsUseCaseError: String, AppError {
  case networkError = "VD200"
  case attestationTimeout = "VD201"
  case invalidClientAttestation = "VD400"
  case invalidKeyAttestation = "VD401"
  case insufficientKeyStorageResistance = "VD402"
  case attestationServiceDeactivated = "VD418"

  var failureReason: String? {
    switch self {
    case .networkError: "Network error during key attestation validation"
    case .attestationTimeout: "Network timeout during key attestation validation"
    case .invalidClientAttestation: "Client attestation was rejected during device security validation"
    case .invalidKeyAttestation: "Key attestation was rejected during device security validation"
    case .insufficientKeyStorageResistance: "Key storage resistance is insufficient for device security validation"
    case .attestationServiceDeactivated: "Attestation service deactivated during key attestation validation"
    }
  }
}
