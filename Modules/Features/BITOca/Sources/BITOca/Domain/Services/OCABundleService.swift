import BITCore
import BITCrypto
import FactoryKit
import Foundation
import Spyable

// MARK: - OCABundleServiceError

enum OCABundleServiceError: String, AppError {
  case invalidOCAUrl = "OC400"
  case invalidOCABundle = "OC401"

  var failureReason: String? {
    switch self {
    case .invalidOCAUrl: "OCA URL in VC type metadata rendering is invalid"
    case .invalidOCABundle: "OCA bundle does not pass SRI validation"
    }
  }
}

// MARK: - OCABundleServiceProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol OCABundleServiceProtocol: Sendable {
  func fetchVcSdJwtOcaBundle(from ocaRendering: VcSdJwtOcaRendering) async throws -> RawOcaBundle?
}

// MARK: - OCABundleService

struct OCABundleService: OCABundleServiceProtocol {

  // MARK: Internal

  func fetchVcSdJwtOcaBundle(from ocaRendering: VcSdJwtOcaRendering) async throws -> RawOcaBundle? {
    guard
      let url = URL(string: ocaRendering.uri),
      let urlScheme = url.scheme,
      let scheme = URLScheme(rawValue: urlScheme)
    else {
      throw OCABundleServiceError.invalidOCAUrl
    }

    return switch scheme {
    case .https:
      try await fetchRawOcaBundle(from: url, with: ocaRendering)
    case .data:
      try await fetchDataRawOcaBundle(from: url, with: ocaRendering)
    }
  }

  // MARK: Private

  @Injected(\.sriValidator) private var sriValidator: SRIValidatorProtocol
  @Injected(\.ocaRepository) private var ocaRepository: OCARepositoryProtocol

  private func fetchRawOcaBundle(from url: URL, with ocaRendering: VcSdJwtOcaRendering) async throws -> RawOcaBundle {
    let rawOcaBundle = try await ocaRepository.fetchOCABundle(from: url)

    guard let uriIntegrity = ocaRendering.uriIntegrity else {
      return rawOcaBundle
    }

    guard try sriValidator.validate(rawOcaBundle, with: uriIntegrity) else {
      throw OCABundleServiceError.invalidOCABundle
    }

    return rawOcaBundle
  }

  private func fetchDataRawOcaBundle(from url: URL, with ocaRendering: VcSdJwtOcaRendering) async throws -> RawOcaBundle {
    guard
      url.isValidOCADataFormat,
      let base64String = url.absoluteString.split(separator: ",").last,
      let rawOcaBundle = Data(base64Encoded: String(base64String))
    else {
      throw OCABundleServiceError.invalidOCABundle
    }

    guard let uriIntegrity = ocaRendering.uriIntegrity else {
      return rawOcaBundle
    }

    let urlData = Data(url.absoluteString.utf8)
    guard try sriValidator.validate(urlData, with: uriIntegrity) else {
      throw OCABundleServiceError.invalidOCABundle
    }

    return rawOcaBundle
  }
}

extension URL {
  fileprivate var isValidOCADataFormat: Bool {
    absoluteString.starts(with: "data:application/json;base64")
  }
}
