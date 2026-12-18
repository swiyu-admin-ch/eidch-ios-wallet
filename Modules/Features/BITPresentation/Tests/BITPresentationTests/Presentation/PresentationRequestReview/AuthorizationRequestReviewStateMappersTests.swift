import BITClaimsPathPointer
import BITCore
import FactoryKit
import FactoryTesting
import Testing
@testable import BITCredentialShared
@testable import BITPresentation

@MainActor
@Suite(.container)
struct AuthorizationRequestReviewStateMappersTests {

  // MARK: Lifecycle

  init() {
    Container.shared.preferredUserLanguageCodes.register { ["en"] }
    compatibleCredentialMock = CompatibleCredential(
      credential: VerifiableCredential.Mock.sample,
      presentingPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName])
  }

  // MARK: Internal

  @Test
  func resultInit() {
    let result = PresentationRequestReviewState.Result(credential: compatibleCredentialMock, verifierDisplay: verifierDisplayMock, colorScheme: colorSchemeMock)

    #expect(result.credential.credential == compatibleCredentialMock.credential)
    #expect(result.credential.colorScheme == colorSchemeMock)
    #expect(result.verifierDisplay == verifierDisplayMock)
    #expect(result.claimBadges == [
      ClaimBadgeViewModel(name: lastName, isSensitive: false),
      ClaimBadgeViewModel(name: firstName, isSensitive: false),
    ])
    #expect(result.clusters == compatibleCredentialMock.requestedClaimClusters)
  }

  @Test
  func resultInit_sensitiveClaim_rightOrder() {
    let photoImage: ClaimsPathPointer = [.string("photoImage")]
    let compatibleCredential = CompatibleCredential(
      credential: compatibleCredentialMock.credential,
      presentingPaths: [CompatibleCredential.Mock.pathFirstName, CompatibleCredential.Mock.pathLastName, photoImage])

    let result = PresentationRequestReviewState.Result(credential: compatibleCredential, verifierDisplay: verifierDisplayMock, colorScheme: colorSchemeMock)

    #expect(result.claimBadges == [
      ClaimBadgeViewModel(name: "Photo", isSensitive: true),
      ClaimBadgeViewModel(name: lastName, isSensitive: false),
      ClaimBadgeViewModel(name: firstName, isSensitive: false),
    ])
  }

  @Test
  func resultInit_noClaim_noClaimBadgesOrClusters() {
    let compatibleCredential = CompatibleCredential(credential: compatibleCredentialMock.credential, presentingPaths: [])

    let result = PresentationRequestReviewState.Result(credential: compatibleCredential, verifierDisplay: verifierDisplayMock, colorScheme: colorSchemeMock)

    #expect(result.claimBadges.isEmpty)
    #expect(result.clusters.isEmpty)
  }

  @Test
  func resultInit_arraysWithDuplicateClaimBadge_rightOrderAndUniqueBadges() {
    let compatibleCredential = CompatibleCredential(credential: .Mock.multiCluster, presentingPaths: [path1, path2])

    let result = PresentationRequestReviewState.Result(credential: compatibleCredential, verifierDisplay: verifierDisplayMock, colorScheme: colorSchemeMock)

    #expect(result.claimBadges == [
      ClaimBadgeViewModel(name: claimName2, isSensitive: true),
      ClaimBadgeViewModel(name: claimName1, isSensitive: false),
      ClaimBadgeViewModel(name: claimName2, isSensitive: false),
    ])
  }

  @Test
  func resultInit_nestedWithDuplicates_rightOrderAndUniqueBadges() {
    let compatibleCredential = CompatibleCredential(credential: .Mock.nestedCluster, presentingPaths: [path1, path2])

    let result = PresentationRequestReviewState.Result(credential: compatibleCredential, verifierDisplay: verifierDisplayMock, colorScheme: colorSchemeMock)

    #expect(result.claimBadges == [
      ClaimBadgeViewModel(name: "Third claim", isSensitive: true),
      ClaimBadgeViewModel(name: claimName2, isSensitive: true),
      ClaimBadgeViewModel(name: claimName1, isSensitive: false),
    ])
  }

  @Test
  func resultInit_simpleTypedArray_oneBadge() {
    let compatibleCredential = CompatibleCredential(credential: .Mock.simpleTypedCluster, presentingPaths: [path1])

    let result = PresentationRequestReviewState.Result(credential: compatibleCredential, verifierDisplay: verifierDisplayMock, colorScheme: colorSchemeMock)

    #expect(result.claimBadges == [ClaimBadgeViewModel(name: "First cluster", isSensitive: true)])
  }

  @Test
  func processingInit() {
    let result = PresentationRequestReviewState.Result(credential: compatibleCredentialMock, verifierDisplay: verifierDisplayMock, colorScheme: colorSchemeMock)

    let processing = PresentationRequestReviewState.Processing(result: result)

    #expect(processing.credential == result.credential)
    #expect(processing.verifierDisplay == result.verifierDisplay)
    #expect(!processing.isMessagePresented)
  }

  // MARK: Private

  private let compatibleCredentialMock: CompatibleCredential
  private let verifierDisplayMock = VerifierDisplay.Mock.sample
  private let colorSchemeMock = "colorScheme"
  private let claimName1 = "First claim"
  private let claimName2 = "Second claim"
  private let firstName = "First name"
  private let lastName = "Last name"
  private let path1: ClaimsPathPointer = [.string("path1")]
  private let path2: ClaimsPathPointer = [.string("path2")]

}
