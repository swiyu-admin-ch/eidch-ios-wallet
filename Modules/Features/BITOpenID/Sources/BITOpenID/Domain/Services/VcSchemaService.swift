import BITCore
import BITCrypto
import FactoryKit
import Foundation
import Spyable

// MARK: - VcSchemaServiceError

enum VcSchemaServiceError: String, AppError {
  case vcSchemaInvalidIntegrity = "VS400"

  var failureReason: String? {
    switch self {
    case .vcSchemaInvalidIntegrity: "Vc schema integrity did not pass validation"
    }
  }
}

// MARK: - VcSchemaServiceProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol VcSchemaServiceProtocol: Sendable {
  func fetch(for typeMetadata: TypeMetadata) async throws -> VcSchema?
}

// MARK: - VcSchemaService

struct VcSchemaService: VcSchemaServiceProtocol {

  // MARK: Internal

  func fetch(for typeMetadata: TypeMetadata) async throws -> VcSchema? {
    guard let schemaUrl = typeMetadata.schemaUrl else {
      return nil
    }

    let vcSchema = try await repository.fetchVcSchemaData(from: schemaUrl)

    guard let schemaIntegrity = typeMetadata.schemaIntegrity else {
      return vcSchema
    }

    guard try sriValidator.validate(vcSchema, with: schemaIntegrity) else {
      throw VcSchemaServiceError.vcSchemaInvalidIntegrity
    }

    return vcSchema
  }

  // MARK: Private

  @Injected(\.sriValidator) private var sriValidator: SRIValidatorProtocol
  @Injected(\.openID4VCIRepository) private var repository: OpenID4VCIRepositoryProtocol

}
