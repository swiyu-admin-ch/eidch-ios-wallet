import BITCore
import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITAnalytics
@testable import BITCredential
@testable import BITCredentialShared
@testable import BITL10n
@testable import BITTestingCore

// MARK: - CredentialDetailUpdateViewModelTests

@Suite(.container) @MainActor
struct CredentialDetailUpdateViewModelTests {

  // MARK: Lifecycle

  init() {
    var credential = VerifiableCredential.Mock.sample
    credential.authentication = CredentialAuthentication(
      accessToken: credential.authentication.accessToken,
      tokenType: credential.authentication.tokenType,
      refreshToken: "refresh-token",
      dpopBinding: credential.authentication.dpopBinding)

    let analytics = AnalyticsProtocolSpy()

    let refreshCredentialUseCaseSpy = RefreshVerifiableCredentialUseCaseProtocolSpy()
    refreshCredentialUseCaseSpy.callAsFunctionUserInitiatedReturnValue = refreshedCredential

    let isCredentialRefreshableUseCaseSpy = IsCredentialRefreshableUseCaseProtocolSpy()
    isCredentialRefreshableUseCaseSpy.callAsFunctionReturnValue = true

    Container.shared.analytics.register { analytics }
    Container.shared.refreshCredentialUseCase.register { refreshCredentialUseCaseSpy }
    Container.shared.isCredentialRefreshableUseCase.register { isCredentialRefreshableUseCaseSpy }

    self.credential = credential
    self.analytics = analytics
    self.refreshCredentialUseCaseSpy = refreshCredentialUseCaseSpy
    self.isCredentialRefreshableUseCaseSpy = isCredentialRefreshableUseCaseSpy
    viewModel = CredentialDetailUpdateViewModel(credential: credential)
  }

  // MARK: Internal

  @Test
  func primaryAction_refreshModeSuccess_callsOnSuccess() async {
    var successCredential: VerifiableCredential?

    await viewModel.primaryAction { credential in
      successCredential = credential
    }

    #expect(successCredential == refreshedCredential)
    #expect(refreshCredentialUseCaseSpy.callAsFunctionUserInitiatedCallsCount == 1)
    #expect(refreshCredentialUseCaseSpy.callAsFunctionUserInitiatedReceivedArguments?.credential == credential)
    #expect(refreshCredentialUseCaseSpy.callAsFunctionUserInitiatedReceivedArguments?.userInitiated == true)
    #expect(!viewModel.isLoading)
    #expect(viewModel.errorCode == nil)
  }

  @Test
  func init_refreshMode_setsIssuerDisplayFromCredential() {
    #expect(viewModel.issuerDisplay == credential.issuerDisplays.findActorDisplayWithFallback())
  }

  @Test
  func primaryAction_refreshModeFailure_showsError() async {
    var successCredential: VerifiableCredential?
    refreshCredentialUseCaseSpy.callAsFunctionUserInitiatedThrowableError = TestingError.error

    await viewModel.primaryAction { credential in
      successCredential = credential
    }

    #expect(successCredential == nil)
    #expect(viewModel.errorCode?.contains(TestingError.error.code) == true)
    #expect(!viewModel.isLoading)
    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  func checkCredentialRefreshability_failure_showsError() async {
    isCredentialRefreshableUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.checkCredentialRefreshability()

    #expect(viewModel.errorCode?.contains(TestingError.error.code) == true)
    #expect(!viewModel.isLoading)
    #expect(analytics.logErrorEventCallsCount == 1)
    #expect(analytics.logErrorEventReceivedErrorEvent?.error() as? TestingError == .error)
  }

  @Test
  func checkCredentialRefreshability_finishes_hidesSkeleton() async {
    #expect(viewModel.isSkeletonPresented)

    await viewModel.checkCredentialRefreshability()

    #expect(!viewModel.isSkeletonPresented)
  }

  @Test
  func checkCredentialRefreshability_failure_hidesSkeleton() async {
    isCredentialRefreshableUseCaseSpy.callAsFunctionThrowableError = TestingError.error

    await viewModel.checkCredentialRefreshability()

    #expect(!viewModel.isSkeletonPresented)
  }

  @Test
  func checkCredentialRefreshability_withDeferredCredential_hidesSkeleton() async {
    let viewModel = CredentialDetailUpdateViewModel(credential: DeferredCredential.Mock.sample)

    await viewModel.checkCredentialRefreshability()

    #expect(!viewModel.isSkeletonPresented)
    #expect(!isCredentialRefreshableUseCaseSpy.callAsFunctionCalled)
  }

  @Test
  func primaryAction_withDeferredCredential_doesNothing() async {
    var successCredential: VerifiableCredential?
    let viewModel = CredentialDetailUpdateViewModel(credential: DeferredCredential.Mock.sample)

    await viewModel.primaryAction { credential in
      successCredential = credential
    }

    #expect(successCredential == nil)
    #expect(!refreshCredentialUseCaseSpy.callAsFunctionUserInitiatedCalled)
    #expect(!viewModel.isLoading)
    #expect(viewModel.errorCode == nil)
  }

  @Test
  func hideError_resetsPresentationState() {
    viewModel.errorCode = "errorCode"

    viewModel.hideError()

    #expect(viewModel.errorCode == nil)
  }

  @Test
  func initialState_credentialRefreshable() {
    #expect(viewModel.title == L10n.tkDisplayrefreshTitle)
    #expect(viewModel.body == L10n.tkDisplayrefreshBody)
  }

  @Test
  func checkCredentialRefreshability_credentialNonRefreshable() async {
    isCredentialRefreshableUseCaseSpy.callAsFunctionReturnValue = false

    await viewModel.checkCredentialRefreshability()

    #expect(isCredentialRefreshableUseCaseSpy.callAsFunctionReceivedCredential == credential)

    #expect(viewModel.title == L10n.credentialUpdateUnavailableTitle)
    #expect(viewModel.body == L10n.credentialUpdateUnavailableBody)
  }

  @Test
  func issuanceDate_neverRefreshedCredential_isLabelledAsIssuance() {
    #expect(viewModel.issuanceDateSectionTitle == L10n.credentialIssuanceSectionTitle)
    #expect(viewModel.issuanceDateCellTitle == L10n.credentialIssuedOnCellTitle)
    #expect(viewModel.issuanceDate == credential.createdAt.formatted(.numericDateAndTime))
  }

  @Test
  func issuanceDate_refreshedCredential_isLabelledAsLastUpdate() {
    let refreshedAt = Date(timeIntervalSince1970: 2_345_678)
    let viewModel = CredentialDetailUpdateViewModel(credential: makeRefreshedCredential(at: refreshedAt))

    #expect(viewModel.issuanceDateSectionTitle == L10n.credentialLastUpdateSectionTitle)
    #expect(viewModel.issuanceDateCellTitle == L10n.credentialUpdatedOnCellTitle)
    #expect(viewModel.issuanceDate == refreshedAt.formatted(.numericDateAndTime))
  }

  @Test(arguments: [CredentialStatus.revoked, .valid])
  func isUpdateEnabled_reflectsCredentialRevocationStatus(status: CredentialStatus) throws {
    var credential = credential
    let index = try #require(credential.bundleItems.firstIndex {
      $0.id == credential.nextPresentableBundleItemId
    })
    credential.bundleItems[index].status = status

    let viewModel = CredentialDetailUpdateViewModel(credential: credential)

    #expect(viewModel.isUpdateEnabled == (status != .revoked))
  }

  // MARK: Private

  private let credential: VerifiableCredential
  private let refreshedCredential = VerifiableCredential.Mock.diploma

  private let analytics: AnalyticsProtocolSpy
  private let refreshCredentialUseCaseSpy: RefreshVerifiableCredentialUseCaseProtocolSpy
  private let isCredentialRefreshableUseCaseSpy: IsCredentialRefreshableUseCaseProtocolSpy
  private let viewModel: CredentialDetailUpdateViewModel

  private func makeRefreshedCredential(at refreshedAt: Date) -> VerifiableCredential {
    VerifiableCredential(
      id: credential.id,
      createdAt: credential.createdAt,
      refreshedAt: refreshedAt,
      bundleItems: credential.bundleItems,
      nextPresentableBundleItemId: credential.nextPresentableBundleItemId,
      format: credential.format,
      issuerUrl: credential.issuerUrl,
      issuer: credential.issuer,
      authentication: credential.authentication,
      issuerDisplays: credential.issuerDisplays,
      displays: credential.displays)
  }

}
