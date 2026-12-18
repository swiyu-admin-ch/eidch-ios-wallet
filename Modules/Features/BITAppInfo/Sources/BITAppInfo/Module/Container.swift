import BITCore
import BITL10n
import FactoryKit
import Foundation
import UIKit

extension Container {

  // MARK: Public

  public var getAppVersionUseCase: Factory<GetAppVersionUseCaseProtocol> {
    self { GetAppVersionUseCase() }
  }

  public var getBuildNumberUseCase: Factory<GetBuildNumberUseCaseProtocol> {
    self { GetBuildNumberUseCase() }
  }

  public var appVersionRepository: Factory<AppVersionRepositoryProtocol> {
    self { BundleAppVersionRepository() }
  }

  public var fetchVersionEnforcementUseCase: Factory<FetchVersionEnforcementUseCaseProtocol> {
    self { FetchVersionEnforcementUseCase() }
  }

  public var getNoticesUseCase: Factory<GetNoticesUseCaseProtocol> {
    self { GetNoticesUseCase() }
  }

  public var hideNoticeUseCase: Factory<HideNoticeUseCaseProtocol> {
    self { HideNoticeUseCase() }
  }

  public var versionEnforcementLoginTimeout: Factory<UInt64> {
    self { 1_000_000_000 }
  }

  public var isVcMigrationTestingEnabled: Factory<Bool> {
    self { false }
  }

  public var versionEnforcementUrl: Factory<URL> {
    self {
      guard let url = URL(string: "https://versioning.trust-infra.swiyu.admin.ch/api/versioning?platform=ios&app_id=wallet") else {
        fatalError("No valid URL for version enforcement")
      }
      return url
    }
  }

  public var versionEnforcementTrustedDids: Factory<[String]> {
    self {
      [
        "did:webvh:QmdQUxfqpECnuHK5b3wNmHiF6zUH41nRx9RVCzEpcKZwCE:identifier-reg.trust-infra.swiyu.admin.ch:api:v1:did:c6e1fa56-248d-45c8-bfc7-42f681539f10",
      ]
    }
  }

  public var appIdentifierRepository: Factory<AppIdentifierRepositoryProtocol> {
    self { AppIdentifierRepository() }
  }

  public var swissProfileLifecycleRepository: Factory<SwissProfileLifecycleRepositoryProtocol> {
    self { self.enforcementRepository() }
  }

  public var deviceInfoProvider: Factory<DeviceInfoProviderProtocol> {
    self { DeviceInfoProvider() }
  }

  // MARK: Internal

  var versionEnforcementRepository: Factory<VersionEnforcementRepositoryProtocol> {
    self { self.enforcementRepository() }
  }

  var noticeRepository: Factory<NoticeRepositoryProtocol> {
    self { NoticeRepository() }
  }

  var versionEnforcementSignatureValidator: Factory<VersionEnforcementSignatureValidatorProtocol> {
    self { VersionEnforcementSignatureValidator() }
  }

  var versionEnforcementCache: Factory<CacheManager<VersionEnforcement.Response>> {
    self { CacheManager() }
  }

  var notices: Factory<[Notice]> {
    self { [
      Notice(
        id: "CB33E48F-48B5-47FD-9028-29573F31CB5B",
        sinceVersion: Version("2.0.0"),
        icon: Assets.testAccounts.lightPngData ?? Data(),
        iconDark: Assets.testAccounts.darkPngData ?? Data(),
        title: L10n.tkHomeAnnouncementTestCredentialsRemovedTitle,
        body: L10n.tkHomeAnnouncementTestCredentialsRemovedBody,
        detailTitle: L10n.tkHomeAnnouncementTestCredentialsRemovedDetailTitle,
        detailBody: L10n.tkHomeAnnouncementTestCredentialsRemovedDetailBody,
        showIfNoEntry: false),
    ] }
  }

  // MARK: Private

  private var enforcementRepository: Factory<VersionEnforcementRepository> {
    self { VersionEnforcementRepository() }.singleton
  }
}

@MainActor
extension Container {

  // MARK: Public

  public var versionEnforcementRouter: Factory<VersionEnforcementRouter> {
    self { VersionEnforcementRouter() }
  }

  // MARK: Internal

  var versionEnforcementModule: ParameterFactory<(VersionEnforcement, VersionEnforcementDelegate), VersionEnforcementModule> {
    self { VersionEnforcementModule(versionEnforcement: $0, delegate: $1) }
  }

  var versionEnforcementViewModel: ParameterFactory<(VersionEnforcementRouterRoutes, VersionEnforcement, VersionEnforcementDelegate), VersionEnforcementViewModel> {
    self { VersionEnforcementViewModel(router: $0, versionEnforcement: $1, delegate: $2) }
  }
}
