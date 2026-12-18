import FactoryKit
import Foundation

@MainActor
extension Container {

  var settingsViewModel: Factory<SettingsViewModel> {
    self { SettingsViewModel() }
  }

  var backupViewModel: Factory<BackupViewModel> {
    self { BackupViewModel() }
  }

  var securitySettingsViewModel: Factory<SecuritySettingsViewModel> {
    self { SecuritySettingsViewModel() }
  }

  var activityHistorySettingsViewModel: Factory<ActivityHistorySettingsViewModel> {
    self { ActivityHistorySettingsViewModel(getActivityHistoryEnabledSubject: self.getActivityHistoryEnabledSubjectUseCase()) }
  }

  var licencesViewModel: Factory<LicencesListViewModel> {
    self { LicencesListViewModel() }
  }

  var technicalInfoViewModel: Factory<TechnicalInfoViewModel> {
    self { TechnicalInfoViewModel() }
  }
}

extension Container {

  public var isBackupEnabled: Factory<Bool> {
    self { false }
  }

  public var isOTPDebugToggleEnabled: Factory<Bool> {
    self { false }
  }

  public var fetchPackagesUseCase: Factory<FetchPackagesUseCaseProtocol> {
    self { FetchPackagesUseCase(filePath: "package-list") }
  }

  public var analyticsRepository: Factory<AnalyticsRepositoryProtocol> {
    self { AnalyticsRepository() }
  }

  public var updateAnalyticsStatusUseCase: Factory<UpdateAnalyticStatusUseCaseProtocol> {
    self { UpdateAnalyticStatusUseCase() }
  }

  public var isAnalyticsEnabledUseCase: Factory<IsAnalyticsEnabledUseCaseProtocol> {
    self { IsAnalyticsEnabledUseCase() }
  }

}

extension Container {

  var getTechnicalInfoUseCase: Factory<GetTechnicalInfoUseCaseProtocol> {
    self { GetTechnicalInfoUseCase() }
  }
}
