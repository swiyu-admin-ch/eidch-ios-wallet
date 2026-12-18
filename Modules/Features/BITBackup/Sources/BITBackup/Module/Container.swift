import BITSwiyuSharedKMP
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

  public var hasBackupCredentialsUseCase: Factory<HasBackupCredentialsUseCaseProtocol> {
    self { HasBackupCredentialsUseCase() }
  }

  // MARK: Internal

  var backupExportRepository: Factory<BackupExportRepositoryProtocol> {
    self { BackupExportRepository() }
  }

  var backup: ParameterFactory<(vcs: [VC], directory: String), BackupEncrypting> {
    self { BITSwiyuSharedKMP.Backup(vcs: $0, directory: $1) }
  }

  var createBackupUseCase: Factory<CreateBackupUseCaseProtocol> {
    self { CreateBackupUseCase() }
  }

  var deleteBackupUseCase: Factory<DeleteBackupUseCaseProtocol> {
    self { DeleteBackupUseCase() }
  }

  var getRecoveryKeyUseCase: Factory<GetRecoveryKeyUseCaseProtocol> {
    self { GetRecoveryKeyUseCase() }
  }

  var rotateRecoveryKeyUseCase: Factory<RotateRecoveryKeyUseCaseProtocol> {
    self { RotateRecoveryKeyUseCase() }
  }

}

@MainActor
extension Container {

  var backupCreationViewModel: ParameterFactory<String, BackupCreationViewModel> {
    self { BackupCreationViewModel(recoveryKey: $0) }
  }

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
