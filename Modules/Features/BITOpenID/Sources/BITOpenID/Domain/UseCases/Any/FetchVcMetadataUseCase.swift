import BITAnyCredentialFormat
import BITOca
import FactoryKit
import Foundation
import Spyable

// MARK: - FetchVcMetadataUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol FetchVcMetadataUseCaseProtocol: Sendable {
  func execute(anyCredential: AnyCredential) async throws -> (VcSchema?, RawOcaBundle?)
  func execute(metadata: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported) async throws -> (VcSchema?, RawOcaBundle?)
}

// MARK: - FetchVcMetadataUseCase

struct FetchVcMetadataUseCase: FetchVcMetadataUseCaseProtocol {

  // MARK: Internal

  func execute(anyCredential: AnyCredential) async throws -> (VcSchema?, RawOcaBundle?) {
    guard let dispatcherFormat = dispatcher[anyCredential.format] else {
      throw CredentialFormatError.formatNotSupported
    }

    let (vcSchema, rawOcaBundle) = try await dispatcherFormat.execute(anyCredential: anyCredential)

    if let vcSchema {
      let claims = anyCredential.getClaimsJSON(.all)
      guard try jsonSchemaValidator.validate(json: claims, with: vcSchema) else {
        throw FetchAnyVerifiableCredentialError.invalidVcSchema
      }
    }
    return (vcSchema, rawOcaBundle)
  }

  func execute(metadata: any CredentialIssuerMetadata.AnyCredentialConfigurationSupported) async throws -> (VcSchema?, RawOcaBundle?) {
    guard let dispatcherFormat = dispatcher[metadata.format] else {
      throw CredentialFormatError.formatNotSupported
    }

    return try await dispatcherFormat.execute(metadata: metadata)
  }

  // MARK: Private

  @Injected(\.fetchVcMetadataForAnyCredentialDispatcher) private var dispatcher: [CredentialFormat: FetchVcMetadataForCredentialUseCaseProtocol]
  @Injected(\.jsonSchemaValidator) private var jsonSchemaValidator: JsonSchemaValidatorProtocol
}
