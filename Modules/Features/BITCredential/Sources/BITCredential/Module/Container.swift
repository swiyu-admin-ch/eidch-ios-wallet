import BITActivity
import BITCredentialShared
import BITJWT
import BITOpenID
import BITVault
import FactoryKit
import Foundation
import NavigatorUI

extension Container {

  // MARK: Public

  public var checkAndUpdateCredentialStatusUseCase: Factory<CheckAndUpdateCredentialStatusUseCaseProtocol> {
    self { CheckAndUpdateCredentialStatusUseCase() }
  }

  public var credentialExternalViewProvider: Factory<(any NavigationViewProviding<CredentialExternalDestinations>)?> {
    self { nil }
  }

  public var credentialRenderer: Factory<CredentialRendererProtocol> {
    self { CredentialRenderer() }
  }

  public var activityActorDisplayRendererImplementation: Factory<ActivityActorDisplayRendererProtocol> {
    self { ActivityActorDisplayRenderer() }
  }

  public var activityCredentialRendererImplementation: Factory<ActivityCredentialRendererProtocol> {
    self { ActivityCredentialRenderer() }
  }

  // MARK: Internal

  var fetchDeferredCredentialService: Factory<FetchDeferredCredentialServiceProtocol> {
    self { FetchDeferredCredentialService() }
  }

  var holderBindingsGenerator: Factory<HolderBindingsGeneratorProtocol> {
    self { HolderBindingsGenerator() }
  }

  var overlayAttributeDateParser: Factory<OverlayAttributeDateParserProtocol> {
    self { OverlayAttributeDateParser() }
  }

  var credentialGenerator: Factory<CredentialGeneratorProtocol> {
    self { CredentialGenerator() }
  }

  var keyBindingGenerator: Factory<KeyBindingGeneratorProtocol> {
    self { KeyBindingGenerator() }
  }

  var metadataCredentialGenerator: Factory<MetadataCredentialGeneratorProtocol> {
    self { MetadataCredentialGenerator() }
  }

  var metadataRenderer: Factory<MetadataRendererProtocol> {
    self { MetadataRenderer() }
  }

  var ocaRenderer: Factory<OcaRendererProtocol> {
    self { OcaRenderer() }
  }

  var issuerDisplayGenerator: Factory<IssuerDisplayGeneratorProtocol> {
    self { IssuerDisplayGenerator() }
  }

  var ocaCredentialGenerator: Factory<OcaCredentialGeneratorProtocol> {
    self { OcaCredentialGenerator() }
  }

  var ocaClusterGenerator: Factory<OcaClusterGeneratorProtocol> {
    self { OcaClusterGenerator() }
  }

  var ocaClaimGenerator: Factory<OcaClaimGeneratorProtocol> {
    self { OcaClaimGenerator() }
  }

  var credentialKeyRepository: Factory<CredentialKeyRepositoryProtocol> {
    self { CredentialKeyRepository() }
  }

  var credentialStatusValidator: Factory<CredentialStatusValidatorProtocol> {
    self { CredentialStatusValidator() }
  }

  var swissProfileStatusEvaluator: Factory<SwissProfileStatusEvaluatorProtocol> {
    self { SwissProfileStatusEvaluator() }
  }

  var fetchMetadataUseCase: Factory<FetchMetadataUseCaseProtocol> {
    self { FetchMetadataUseCase() }
  }

  var isCredentialRefreshableUseCase: Factory<IsCredentialRefreshableUseCaseProtocol> {
    self { IsCredentialRefreshableUseCase() }
  }
}

// MARK: - Credential detail

extension Container {

  @MainActor
  var credentialDetailViewModel: ParameterFactory<UUID, CredentialDetailViewModel> {
    self { CredentialDetailViewModel($0, getActivityHistoryEnabledSubject: self.getActivityHistoryEnabledSubjectUseCase()) }
  }

  @MainActor
  var credentialDetailUpdateViewModel: ParameterFactory<CredentialProtocol, CredentialDetailUpdateViewModel> {
    self { CredentialDetailUpdateViewModel(credential: $0) }
  }
}

// MARK: - Use cases

extension Container {

  // MARK: Public

  public var getCredentialListUseCase: Factory<GetCredentialListUseCaseProtocol> {
    self { GetCredentialListUseCase() }
  }

  public var deleteCredentialUseCase: Factory<DeleteCredentialUseCaseProtocol> {
    self { DeleteCredentialUseCase() }
  }

  public var fetchCredentialUseCase: Factory<FetchCredentialUseCaseProtocol> {
    self { FetchCredentialUseCase() }
  }

  public var prepareCredentialIssuanceUseCase: Factory<PrepareCredentialIssuanceUseCaseProtocol> {
    self { PrepareCredentialIssuanceUseCase() }
  }

  public var getCredentialDisplayUseCase: Factory<GetCredentialDisplayUseCaseProtocol> {
    self { GetCredentialDisplayUseCase() }
  }

  public var refreshCredentialsUseCase: Factory<RefreshCredentialsUseCaseProtocol> {
    self { RefreshCredentialsUseCase() }
  }

  public var checkIdentityTrustAndActorComplianceUseCase: Factory<CheckIdentityTrustAndActorComplianceUseCaseProtocol> {
    self { CheckIdentityTrustAndActorComplianceUseCase() }
  }

  public var acceptCredentialUseCase: Factory<AcceptCredentialUseCaseProtocol> {
    self { AcceptCredentialUseCase() }
  }

  public var getCredentialDetailUseCase: Factory<GetCredentialDetailUseCaseProtocol> {
    self { GetCredentialDetailUseCase() }
  }

  // MARK: Internal

  var protectedIssuanceValidator: Factory<ProtectedIssuanceValidatorProtocol> {
    self { ProtectedIssuanceValidator() }
  }

  var getCredentialIssuanceSummaryUseCase: Factory<GetCredentialIssuanceSummaryUseCaseProtocol> {
    self { GetCredentialIssuanceSummaryUseCase() }
  }

  var valueTypeResolver: Factory<ValueTypeResolverProtocol> {
    self { ValueTypeResolver() }
  }

  var refreshDeferredCredentialUseCase: Factory<RefreshDeferredCredentialUseCaseProtocol> {
    self { RefreshDeferredCredentialUseCase() }
  }

  var refreshVerifiableCredentialsUseCase: Factory<RefreshVerifiableCredentialsUseCaseProtocol> {
    self { RefreshVerifiableCredentialsUseCase() }
  }

  var refreshCredentialUseCase: Factory<RefreshVerifiableCredentialUseCaseProtocol> {
    self { RefreshVerifiableCredentialUseCase() }
  }

  var maxConcurrentVerifiableCredentialRefreshes: Factory<Int> {
    self { 3 }
  }

  var maxConcurrentStatusChecks: Factory<Int> {
    self { 10 }
  }

  var credentialExpiryRefreshRange: Factory<TimeInterval> {
    self { 30 * 24 * 60 * 60 }
  }

  var getCredentialRefreshThresholdUseCase: Factory<GetCredentialRefreshThresholdUseCaseProtocol> {
    self { GetCredentialRefreshThresholdUseCase() }
  }

  var mapCredentialsToKeyBindingsUseCase: Factory<MapCredentialsToKeyBindingsUseCaseProtocol> {
    self { MapCredentialsToKeyBindingsUseCase() }
  }

}

// MARK: - Repositories

extension Container {

  public var credentialRepository: Factory<CredentialRepositoryProtocol> {
    self { CredentialRepository() }
  }

  public var presentationRepository: Factory<PresentationRepositoryProtocol> {
    self { PresentationRepository() }
  }

}
