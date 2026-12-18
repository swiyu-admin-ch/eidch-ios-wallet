import FactoryKit
import Foundation
import NavigatorUI

extension Container {

  // MARK: Public

  public var getCredentialActivitiesUseCase: Factory<GetCredentialActivitiesUseCaseProtocol> {
    self { GetCredentialActivitiesUseCase() }
  }

  public var getActivityDetailUseCase: Factory<GetActivityDetailUseCaseProtocol> {
    self { GetActivityDetailUseCase() }
  }

  public var deleteActivityUseCase: Factory<DeleteActivityUseCaseProtocol> {
    self { DeleteActivityUseCase() }
  }

  public var activityExternalViewProvider: Factory<(any NavigationViewProviding<ActivityExternalViews>)?> {
    self { nil }
  }

  public var getActivityHistoryEnabledSubjectUseCase: Factory<GetActivityHistoryEnabledSubjectUseCaseProtocol> {
    self { GetActivityHistoryEnabledSubjectUseCase() }
  }

  public var setActivityHistoryEnabledUseCase: Factory<SetActivityHistoryEnabledUseCaseProtocol> {
    self { SetActivityHistoryEnabledUseCase() }
  }

  public var deleteAllActivitiesUseCase: Factory<DeleteAllActivitiesUseCaseProtocol> {
    self { DeleteAllActivitiesUseCase() }
  }

  public var activityRepository: Factory<ActivityRepositoryProtocol> {
    self { ActivityRepository() }.cached
  }

  public var activityDetailFactory: Factory<ActivityDetailFactoryProtocol> {
    self { ActivityDetailFactory() }
  }

  public var activityListItemFactory: Factory<ActivityListItemFactoryProtocol> {
    self { ActivityListItemFactory() }
  }

  public var activityActorDisplayRenderer: Factory<ActivityActorDisplayRendererProtocol> {
    self { UnregisteredActivityService() }
  }

  public var activityCredentialRenderer: Factory<ActivityCredentialRendererProtocol> {
    self { UnregisteredActivityService() }
  }

  public var presentedClaimsResolver: Factory<PresentedClaimsResolverProtocol> {
    self { UnregisteredActivityService() }
  }

  public var actorComplianceReader: Factory<ActorComplianceReaderProtocol> {
    self { UnregisteredActivityService() }
  }

  // MARK: Internal

  @MainActor
  var activityListViewModel: ParameterFactory<UUID, ActivityListViewModel> {
    self { ActivityListViewModel($0) }
  }

  var checkAppRequestDetector: Factory<CheckAppRequestDetectorProtocol> {
    self { CheckAppRequestDetector() }
  }
}
