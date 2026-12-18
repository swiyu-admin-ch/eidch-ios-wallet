import BITOca
import BITOpenID
import Foundation

enum RenderingSource {
  case oca(OcaBundle)
  case metadata(any CredentialIssuerMetadata.AnyCredentialConfigurationSupported)

  // MARK: Lifecycle

  init?(ocaBundle: OcaBundle?, metadata: CredentialIssuerMetadata?, selectedConfigurationId: String?, vct: String? = nil) {
    if let ocaBundle {
      self = .oca(ocaBundle)
    } else if let configuration = metadata.flatMap({ Self.configuration(in: $0, selectedConfigurationId: selectedConfigurationId, vct: vct) }) {
      self = .metadata(configuration)
    } else {
      return nil
    }
  }

  // MARK: Internal

  static func needsVct(ocaBundle: OcaBundle?, metadata: CredentialIssuerMetadata?, selectedConfigurationId: String?) -> Bool {
    ocaBundle == nil && selectedConfigurationId == nil && (metadata?.credentialConfigurationsSupported.count ?? 0) > 1
  }

  // MARK: Private

  private static func configuration(
    in metadata: CredentialIssuerMetadata,
    selectedConfigurationId: String?,
    vct: String?)
    -> (any CredentialIssuerMetadata.AnyCredentialConfigurationSupported)?
  {
    let configurations = metadata.credentialConfigurationsSupported
    if let selectedConfigurationId {
      return configurations[selectedConfigurationId]
    }
    if configurations.count == 1 {
      return configurations.values.first
    }
    guard let vct else { return nil }
    return configurations.values.first { ($0 as? CredentialIssuerMetadata.VcSdJwtCredentialConfigurationSupported)?.vct == vct }
  }
}
