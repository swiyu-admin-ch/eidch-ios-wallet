import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOca
@testable import BITTestingCore

// MARK: - OcaRendererTests

@Suite(.container)
struct OcaRendererTests {

  // MARK: Lifecycle

  init() throws {
    let captureBaseDisplayGeneratorSpy = CaptureBaseDisplayGeneratorProtocolSpy()
    let ocaClusterGeneratorSpy = OcaClusterGeneratorProtocolSpy()
    Container.shared.captureBaseDisplayGenerator.register { captureBaseDisplayGeneratorSpy }
    Container.shared.ocaClusterGenerator.register { ocaClusterGeneratorSpy }

    let ocaBundle = try OcaBundler().createOcaBundle(OcaBundle.Mock.chasseralData)
    ocaClusterGeneratorSpy.generateFromCredentialFormatOcaBundleReturnValue = [CredentialClaimCluster.Mock.singleLevel]
    captureBaseDisplayGeneratorSpy.generateFromReturnValue = [
      CaptureBaseDisplay(captureBaseDigest: ocaBundle.rootCaptureBaseDigest, language: "de-CH", theme: "light", logo: URL(string: "data:image/png;base64,"), primaryBackgroundColor: "#ffffff", primaryField: "summary de-CH", metaName: "credential de-CH"),
      CaptureBaseDisplay(captureBaseDigest: ocaBundle.rootCaptureBaseDigest, language: "en-US", theme: "light", logo: URL(string: "data:image/png;base64,"), primaryBackgroundColor: "#000000", primaryField: "summary en-US", metaName: "credential en-US"),
      CaptureBaseDisplay(captureBaseDigest: "other-digest", language: "fr-CH", theme: "light", logo: nil, primaryBackgroundColor: "#000000", primaryField: "summary fr-CH", metaName: "credential fr-CH"),
    ]

    self.captureBaseDisplayGeneratorSpy = captureBaseDisplayGeneratorSpy
    self.ocaClusterGeneratorSpy = ocaClusterGeneratorSpy
    self.ocaBundle = ocaBundle
    renderer = OcaRenderer()
  }

  // MARK: Internal

  @Test
  func displays_returnsRootCaptureBaseDisplaysOnly() {
    let displays = renderer.displays(from: ocaBundle)

    assertCredentialDisplays(displays, derivedFromOCA: true)
  }

  @Test
  func displays_noCaptureBaseDisplays_returnsNoDisplays() {
    captureBaseDisplayGeneratorSpy.generateFromReturnValue = []

    #expect(renderer.displays(from: ocaBundle).isEmpty)
  }

  @Test
  func displays_noRootCaptureBaseDigest_returnsNoDisplays() throws {
    let captureBase = CaptureBase1x0(digest: "digest", attributes: [:], classification: nil, flaggedAttributes: nil)
    let ocaBundle = try OcaBundle(captureBases: [captureBase], overlays: [])

    #expect(renderer.displays(from: ocaBundle).isEmpty)
  }

  @Test
  func clusters_returnsClustersFromOcaClusterGenerator() throws {
    let clusters = try renderer.clusters(for: JSON.Mock.credentialNested, format: .vcSdJwt, ocaBundle: ocaBundle)

    #expect(clusters == [CredentialClaimCluster.Mock.singleLevel])
    #expect(ocaClusterGeneratorSpy.generateFromCredentialFormatOcaBundleReceivedArguments?.credentialFormat == .vcSdJwt)
  }

  // MARK: Private

  private let captureBaseDisplayGeneratorSpy: CaptureBaseDisplayGeneratorProtocolSpy
  private let ocaClusterGeneratorSpy: OcaClusterGeneratorProtocolSpy
  private let ocaBundle: OcaBundle
  private let renderer: OcaRenderer
}
