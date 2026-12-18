import BITAnyCredentialFormat
import BITCore
import BITCredentialShared
import BITOca
import FactoryKit
import Foundation
import Spyable

// MARK: - OcaRendererProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
protocol OcaRendererProtocol: Sendable {
  func displays(from ocaBundle: OcaBundle) -> [CredentialDisplay]
  func clusters(for claims: JSON, format: CredentialFormat, ocaBundle: OcaBundle) throws -> [CredentialClaimCluster]
}

// MARK: - OcaRenderer

struct OcaRenderer: OcaRendererProtocol {

  // MARK: Internal

  func displays(from ocaBundle: OcaBundle) -> [CredentialDisplay] {
    captureBaseDisplayGenerator.generate(from: ocaBundle)
      .filter { $0.captureBaseDigest == ocaBundle.rootCaptureBaseDigest }
      .map { display in
        CredentialDisplay(
          name: display.metaName,
          backgroundColor: display.primaryBackgroundColor,
          theme: display.theme,
          locale: display.language,
          logoBase64: display.logo?.dataURLData,
          summary: display.primaryField ?? display.metaDescription)
      }
  }

  func clusters(for claims: JSON, format: CredentialFormat, ocaBundle: OcaBundle) throws -> [CredentialClaimCluster] {
    try ocaClusterGenerator.generate(
      from: claims,
      credentialFormat: format,
      ocaBundle: ocaBundle)
  }

  // MARK: Private

  @Injected(\.captureBaseDisplayGenerator) private var captureBaseDisplayGenerator: CaptureBaseDisplayGeneratorProtocol
  @Injected(\.ocaClusterGenerator) private var ocaClusterGenerator: OcaClusterGeneratorProtocol
}
