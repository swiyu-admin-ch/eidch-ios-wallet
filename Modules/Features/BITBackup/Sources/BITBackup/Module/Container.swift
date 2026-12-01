import FactoryKit
import UIKit

extension Container {

  // MARK: Public

  public var backupRepository: Factory<BackupRepositoryProtocol> {
    self { BackupRepository() }
  }

  public var getLastBackupDateUseCase: Factory<GetLastBackupDateUseCaseProtocol> {
    self { GetLastBackupDateUseCase() }
  }

  // MARK: Internal

  var getRecoveryKeyUseCase: Factory<GetRecoveryKeyUseCaseProtocol> {
    self { GetRecoveryKeyUseCase() }
  }

  var rotateRecoveryKeyUseCase: Factory<RotateRecoveryKeyUseCaseProtocol> {
    self { RotateRecoveryKeyUseCase() }
  }

}

@MainActor
extension Container {

  var backupRecoveryKeyViewModel: ParameterFactory<BackupRecoveryKeyViewModel.Mode, BackupRecoveryKeyViewModel> {
    self { BackupRecoveryKeyViewModel(mode: $0) }
  }

  var backupRecoveryKeyConfirmationViewModel: Factory<BackupRecoveryKeyConfirmationViewModel> {
    self { BackupRecoveryKeyConfirmationViewModel() }
  }

  var backupPasteboard: Factory<UIPasteboard> {
    self { UIPasteboard.general }
  }

}
