import BITCore
import BITCredentialShared
import BITL10n
import FactoryKit
import Observation

@MainActor
@Observable
final class CredentialDetailUpdateViewModel: ViewModel {

  // MARK: Lifecycle

  init(credential: CredentialProtocol) {
    self.credential = credential
    issuerDisplay = credential.issuerDisplays.findActorDisplayWithFallback()
    isLoading = false
    isSkeletonPresented = true
    errorCode = nil
    isRefreshable = true
    super.init()
  }

  // MARK: Internal

  var isLoading: Bool
  private(set) var isSkeletonPresented: Bool
  var errorCode: String?

  private(set) var isRefreshable: Bool

  let issuerDisplay: CredentialIssuerDisplay?

  var isUpdateEnabled: Bool {
    verifiableCredential?.isRevoked != true
  }

  var title: String {
    isRefreshable ? L10n.tkDisplayrefreshTitle : L10n.credentialUpdateUnavailableTitle
  }

  var body: String {
    isRefreshable ? L10n.tkDisplayrefreshBody : L10n.credentialUpdateUnavailableBody
  }

  var issuanceDateSectionTitle: String {
    isRefreshed ? L10n.credentialLastUpdateSectionTitle : L10n.credentialIssuanceSectionTitle
  }

  var issuanceDateCellTitle: String {
    isRefreshed ? L10n.credentialUpdatedOnCellTitle : L10n.credentialIssuedOnCellTitle
  }

  var issuanceDate: String {
    (verifiableCredential?.refreshedAt ?? credential.createdAt).formatted(.numericDateAndTime)
  }

  func primaryAction(onSuccess: @escaping (VerifiableCredential) -> Void) async {
    guard !isLoading, let verifiableCredential else {
      return
    }

    errorCode = nil
    isLoading = true
    defer { isLoading = false }

    do {
      let refreshedCredential = try await refreshCredentialUseCase(verifiableCredential)
      onSuccess(refreshedCredential)
    } catch {
      let errorEvent = log(error)
      errorCode = errorEvent.displayCode
    }
  }

  func hideError() {
    errorCode = nil
  }

  func checkCredentialRefreshability() async {
    defer { isSkeletonPresented = false }
    guard let verifiableCredential else {
      return
    }

    errorCode = nil

    do {
      isRefreshable = try await isCredentialRefreshableUseCase(verifiableCredential)
    } catch {
      let errorEvent = log(error)
      errorCode = errorEvent.displayCode
    }
  }

  // MARK: Private

  @ObservationIgnored @Injected(\.refreshCredentialUseCase) private var refreshCredentialUseCase: RefreshVerifiableCredentialUseCaseProtocol
  @ObservationIgnored @Injected(\.isCredentialRefreshableUseCase) private var isCredentialRefreshableUseCase: IsCredentialRefreshableUseCaseProtocol

  private let credential: CredentialProtocol

  private var verifiableCredential: VerifiableCredential? {
    credential as? VerifiableCredential
  }

  private var isRefreshed: Bool {
    verifiableCredential?.refreshedAt != nil
  }

}
