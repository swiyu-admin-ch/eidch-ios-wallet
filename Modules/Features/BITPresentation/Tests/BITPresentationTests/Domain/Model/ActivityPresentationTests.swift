import FactoryKit
import Foundation
import Testing
@testable import BITActivity
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITOpenID
@testable import BITPresentation
@testable import BITTestingCore

// MARK: - ActivityPresentationTests

struct ActivityPresentationTests {

  // MARK: Internal

  enum AuthorizationRequestKind: CaseIterable {
    case plain
    case jwt

    var activityType: ActivityType {
      switch self {
      case .plain: .presentationAccepted
      case .jwt: .presentationDeclined
      }
    }
  }

  @Test(arguments: AuthorizationRequestKind.allCases)
  func init_mapsDataCorrectly(authorizationRequest: AuthorizationRequestKind) throws {
    let context = makeContext(authorizationRequest)

    let activity = try Activity(context: context, credential: #require(context.selectedCredential), type: authorizationRequest.activityType)

    assertActivity(
      activity,
      type: authorizationRequest.activityType,
      verifierDisplays: context.verifierDisplays)
  }

  @Test
  func init_severalBundleItems_snapshotsThePresentedOne() throws {
    let credential = try makeCredential(presentedStatus: .revoked, otherStatus: .valid)
    let presented = try #require(credential.presentableBundleItem)

    let activity = Activity(context: contextMock, credential: CompatibleCredential(credential: credential, presentingPaths: []), type: .presentationAccepted)

    #expect(activity.bundleItem?.statusListState == .revoked)
    #expect(activity.bundleItem?.payload == presented.payload)
  }

  @Test
  func init_noPresentableBundleItem_snapshotsNoBundleItem() {
    var credential = VerifiableCredential.Mock.sample
    credential.bundleItems = []

    let activity = Activity(context: contextMock, credential: CompatibleCredential(credential: credential, presentingPaths: []), type: .presentationAccepted)

    #expect(activity.bundleItem == nil)
  }

  // MARK: Private

  private static let rawAuthorizationRequestMock = Data("rawAuthorizationRequest".utf8)

  private let contextMock = AuthorizationRequestContext.Mock.vcSdJwtSample
  private let jwtContextMock = AuthorizationRequestContext(authorizationRequestJWS: AuthorizationRequestJWS.Mock.sample, compatibleCredentials: [CompatibleCredential.Mock.BIT])

  private func makeContext(_ kind: AuthorizationRequestKind) -> AuthorizationRequestContext {
    switch kind {
    case .plain:
      contextMock.authorizationRequest.raw = Self.rawAuthorizationRequestMock
      return contextMock
    case .jwt:
      return jwtContextMock
    }
  }

  private func makeCredential(presentedStatus: CredentialStatus, otherStatus: CredentialStatus) throws -> VerifiableCredential {
    var credential = VerifiableCredential.Mock.sample
    var presented = try #require(credential.presentableBundleItem)
    presented.status = presentedStatus
    let other = BundleItem(payload: Data("other-token".utf8), status: otherStatus)
    credential.bundleItems = [other, presented]
    return credential
  }

  private func assertActivity(_ activity: Activity, type: ActivityType, verifierDisplays: [VerifierDisplay]) {
    #expect(activity.type == type)
    #expect(activity.isCheckApp == false)

    #expect(activity.claims.count == 2)
    let paths = activity.claims.map(\.path)
    #expect(paths.contains("[\"firstName\"]"))
    #expect(paths.contains("[\"lastName\"]"))

    #expect(activity.actorDisplays.count == verifierDisplays.count)
    for display in activity.actorDisplays {
      guard let verifierDisplay = verifierDisplays.first(where: { $0.locale == display.locale }) else {
        Issue.record("Missing verifier display for locale \(String(describing: display.locale))")
        continue
      }
      #expect(display.name == verifierDisplay.name)
      #expect(display.image == verifierDisplay.logo)
    }
  }
}
