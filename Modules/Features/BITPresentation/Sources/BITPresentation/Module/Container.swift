import BITActivity
import BITSwiyuShared
import BITSwiyuSharedKMP
import BITTheming
import FactoryKit
import NavigatorUI

@MainActor
extension Container {

  var presentationRequestReviewViewModel: ParameterFactory<AuthorizationRequestContext, PresentationRequestReviewViewModel> {
    self {
      PresentationRequestReviewViewModel(context: $0)
    }
  }

  var compatibleCredentialViewModel: ParameterFactory<AuthorizationRequestContext, CompatibleCredentialViewModel> {
    self { CompatibleCredentialViewModel(context: $0) }
  }

  var unregisteredRequestViewModel: ParameterFactory<AuthorizationRequestContext, UnregisteredRequestViewModel> {
    self { UnregisteredRequestViewModel(context: $0) }
  }

  var presentationResultViewModel: ParameterFactory<(state: PresentationResult, context: AuthorizationRequestContext), PresentationResultViewModel> {
    self { PresentationResultViewModel(state: $0, context: $1) }
  }

  var presentationErrorViewModel: ParameterFactory<(dataset: ErrorDataset, context: AuthorizationRequestContext?), PresentationErrorViewModel> {
    self { PresentationErrorViewModel(dataset: $0, context: $1) }
  }

  var declinePresentationUseCase: Factory<DeclinePresentationUseCaseProtocol> {
    self { DeclinePresentationUseCase() }
  }

  var submitPresentationUseCase: Factory<SubmitPresentationUseCaseProtocol> {
    self { SubmitPresentationUseCase() }
  }

  var noCompatibleCredentialViewModel: ParameterFactory<AuthorizationRequestContext, NoCompatibleCredentialViewModel> {
    self {
      NoCompatibleCredentialViewModel(context: $0)
    }
  }
}

// MARK: - UseCase

extension Container {

  // MARK: Public

  public var presentationExternalViewProvider: Factory<(any NavigationViewProviding<PresentationExternalDestinations>)?> {
    self { nil }
  }

  public var getCompatibleCredentialsUseCase: Factory<GetCompatibleCredentialsUseCaseProtocol> {
    self { GetCompatibleCredentialsUseCase() }
  }

  public var dcqlCredentialMatcher: Factory<DcqlCredentialMatcherProtocol> {
    self { DcqlCredentialMatcher() }
  }

  public var presentedClaimsResolverImplementation: Factory<PresentedClaimsResolverProtocol> {
    self { PresentedClaimsResolver() }
  }

  public var authorizationResponseBodyGenerator: Factory<AuthorizationResponseBodyGeneratorProtocol> {
    self { AuthorizationResponseBodyGenerator() }
  }

  public var proximityPresentationRepository: Factory<ProximityPresentationRepositoryProtocol> {
    self { ProximityPresentationRepository() }.cached
  }

  // MARK: Internal

  var dcqlPayloadMatcher: Factory<DcqlPayloadMatcherProtocol> {
    self { DcqlPayloadMatcher() }
  }

  var proximityPresentationController: Factory<ProximityPresentationControllerProtocol> {
    self {
      KMP.Proximity().initialize()
      return ProximityPresentationController()
    }
  }

  var loadingMessageDelay: Factory<Double> {
    self { 5 }
  }

  var declinePresentationRequestDelay: Factory<UInt64> {
    self { 1_000_000_000 }
  }
}
