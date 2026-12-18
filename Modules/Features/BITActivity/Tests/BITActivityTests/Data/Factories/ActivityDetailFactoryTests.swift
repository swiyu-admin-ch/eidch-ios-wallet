import BITCredentialShared
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITActivity

@Suite(.container)
struct ActivityDetailFactoryTests {

  // MARK: Lifecycle

  init() {
    Container.shared.preferredUserLanguageCodes.register { ["de"] }
    Container.shared.preferredUserLocales.register { ["de-CH"] }
  }

  // MARK: Internal

  @Test
  func callAsFunction_issuance_buildsTheDetailWithTheIssuanceEvidence() {
    let detail = factory(
      .issuance(Self.issuance),
      actorDisplays: [Self.englishDisplay, Self.germanDisplay],
      actorTrust: .trusted,
      actorCompliance: ActivityActorCompliance(status: .notCompliant, reasons: [Self.englishReason, Self.germanReason]),
      credential: Self.credential)

    #expect(detail == ActivityDetail(
      id: Self.issuance.id,
      type: .issuance,
      createdAt: Self.issuance.createdAt,
      actorDisplay: Self.germanDisplay,
      actorTrust: .trusted,
      actorCompliance: .notCompliant,
      nonComplianceReasonDisplay: Self.germanReason,
      credential: Self.credential,
      reportEvidence: .issuance(IssuanceActivityEvidence(
        issuerDid: "did:example:issuer",
        issuerUrl: "https://issuer.example",
        createdAt: Self.issuance.createdAt,
        signedMetadataJwt: "metadata",
        ocaBundle: "oca",
        issuedCredential: "payload"))))
  }

  @Test
  func callAsFunction_presentation_buildsTheDetailWithThePresentationEvidence() {
    let detail = factory(
      .presentation(Self.presentation),
      actorDisplays: [],
      actorTrust: .trustedCheckApp,
      actorCompliance: ActivityActorCompliance(status: .compliant, reasons: []),
      credential: Self.credential)

    #expect(detail == ActivityDetail(
      id: Self.presentation.id,
      type: .presentationDeclined,
      createdAt: Self.presentation.createdAt,
      actorDisplay: nil,
      actorTrust: .trustedCheckApp,
      actorCompliance: .compliant,
      nonComplianceReasonDisplay: nil,
      credential: Self.credential,
      reportEvidence: .presentation(PresentationActivityEvidence(
        authorizationRequestJwt: "request",
        createdAt: Self.presentation.createdAt,
        presentedCredentialIssuerDid: "did:example:issuer"))))
  }

  @Test
  func callAsFunction_issuanceWithoutPayload_hasNoIssuedCredentialInTheEvidence() {
    let issuance = IssuanceActivityRecord.Mock.create(displayedItemId: nil, displayedItemPayload: nil, signedMetadataJwt: nil)

    let detail = factory(
      .issuance(issuance),
      actorDisplays: [],
      actorTrust: .trusted,
      actorCompliance: ActivityActorCompliance(status: .notCompliant, reasons: []),
      credential: Self.credential)

    guard case .issuance(let evidence) = detail.reportEvidence else {
      Issue.record("Expected issuance evidence")
      return
    }
    #expect(evidence.issuedCredential == nil)
    #expect(evidence.signedMetadataJwt == nil)
    #expect(detail.nonComplianceReasonDisplay == nil)
  }

  // MARK: Private

  private static let englishDisplay = ActivityActorDisplay(name: "English", locale: "en-CH")
  private static let germanDisplay = ActivityActorDisplay(name: "Deutsch", locale: "de-CH")
  private static let englishReason = NonComplianceReasonDisplay(locale: "en-CH", reason: "English reason")
  private static let germanReason = NonComplianceReasonDisplay(locale: "de-CH", reason: "Deutscher Grund")
  private static let credential = ActivityDetailCredential.Mock.default
  private static let issuance = IssuanceActivityRecord.Mock.default
  private static let presentation = PresentationActivityRecord.Mock.create(type: .presentationDeclined)

  private let factory = ActivityDetailFactory()
}
