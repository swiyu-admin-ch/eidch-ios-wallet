import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnyCredentialFormat
@testable import BITClaimsPathPointer
@testable import BITCore
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITCrypto
@testable import BITOpenID
@testable import BITTestingCore

// MARK: - MetadataRendererTests

@Suite(.container)
struct MetadataRendererTests {

  // MARK: Lifecycle

  init() {
    Container.shared.imageValidator.register { ImageValidatorProtocolSpy() }
    Container.shared.valueTypeResolver.register { ValueTypeResolver() }
    renderer = MetadataRenderer()
  }

  // MARK: Internal

  @Test
  func displays_returnsConfigurationDisplays() throws {
    let displays = try renderer.displays(for: selectedConfiguration())

    assertCredentialDisplays(displays)
  }

  @Test
  func clusters_buildsClustersFromClaimsAndMetadata() throws {
    let clusters = try renderer.clusters(for: JSON.Mock.credentialComplex, configuration: selectedConfiguration())

    #expect(clusters.count == 1)

    let rootCluster = try #require(clusters.first)
    #expect(rootCluster.path == [])
    #expect(rootCluster.claims.count == 3)
    #expect(rootCluster.childClusters.count == 1)

    let rootClaimPaths = Set(rootCluster.claims.map(\.path.stringValue))
    #expect(rootClaimPaths == Set([
      Self.birthMiddleNamePath.stringValue,
      Self.salutationPath.stringValue,
      Self.msisdnPath.stringValue,
    ]))

    let verifiedClaimsCluster = try #require([.string("verified_claims")].findCluster(in: clusters))
    #expect(verifiedClaimsCluster.displays.count == 2)

    let evidenceArrayCluster = try #require(Self.evidenceArrayPath.findCluster(in: clusters))
    #expect(evidenceArrayCluster.order == 5)
    #expect(evidenceArrayCluster.displays.count == 2)
    #expect(evidenceArrayCluster.claims.isEmpty)
    #expect(evidenceArrayCluster.childClusters.count == 1)

    let evidenceItemCluster = try #require(Self.evidenceItemPath.findCluster(in: clusters))
    #expect(evidenceItemCluster.claims.count == 3)
    #expect(evidenceItemCluster.childClusters.count == 1)

    let issuerCluster = try #require(Self.issuerPath.findCluster(in: clusters))
    #expect(issuerCluster.claims.count == 2)

    let issuerNameClaim = try #require(Self.issuerNamePath.findClaim(in: clusters))
    #expect(issuerNameClaim.value == "Stadt Augsburg")
    #expect(issuerNameClaim.displays.count == 2)

    let nationalitiesCluster = try #require(Self.nationalitiesArrayPath.findCluster(in: clusters))
    #expect(nationalitiesCluster.order == 20)
    #expect(nationalitiesCluster.displays.count == 2)
    #expect(nationalitiesCluster.claims.count == 2)
    #expect(Set(nationalitiesCluster.claims.compactMap(\.value)) == Set(["DE", "FR"]))
  }

  @Test
  func metadataWithoutDisplays_returnsNoDisplays() throws {
    let configuration = try #require(CredentialIssuerMetadata.Mock.simpleSampleWithoutDisplays.credentialConfigurationsSupported.first?.value)

    let displays = renderer.displays(for: configuration)
    let clusters = try renderer.clusters(for: JSON.Mock.credentialComplex, configuration: configuration)

    let everyClaimHasNoDisplay = allClaims(in: clusters).allSatisfy(\.displays.isEmpty)
    #expect(displays.isEmpty)
    #expect(everyClaimHasNoDisplay)
  }

  // MARK: Private

  private static let credentialName = "credentialName"

  private static let evidenceArrayPath: ClaimsPathPointer = [.string("verified_claims"), .string("verification"), .string("evidence"), .null]
  private static let evidenceItemPath: ClaimsPathPointer = [.string("verified_claims"), .string("verification"), .string("evidence"), .index(0)]
  private static let issuerPath: ClaimsPathPointer = [.string("verified_claims"), .string("verification"), .string("evidence"), .index(0), .string("document"), .string("issuer")]
  private static let issuerNamePath: ClaimsPathPointer = issuerPath + [.string("name")]
  private static let nationalitiesArrayPath: ClaimsPathPointer = [.string("verified_claims"), .string("claims"), .string("nationalities"), .null]
  private static let birthMiddleNamePath: ClaimsPathPointer = [.string("birth_middle_name")]
  private static let salutationPath: ClaimsPathPointer = [.string("salutation")]
  private static let msisdnPath: ClaimsPathPointer = [.string("msisdn")]

  private let renderer: MetadataRenderer

  private func selectedConfiguration() throws -> any CredentialIssuerMetadata.AnyCredentialConfigurationSupported {
    try #require(CredentialIssuerMetadata.Mock.credentialComplex.credentialConfigurationsSupported[Self.credentialName])
  }

  private func allClaims(in clusters: [CredentialClaimCluster]) -> [CredentialClaim] {
    clusters.flatMap { $0.claims + allClaims(in: $0.childClusters) }
  }
}
