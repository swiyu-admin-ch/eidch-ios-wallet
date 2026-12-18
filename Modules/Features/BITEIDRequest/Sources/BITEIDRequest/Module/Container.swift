import BITAVWrapper
import BITEIDRequestShared
import FactoryKit
import Foundation
import NavigatorUI
import Spyable

@MainActor
extension Container {

  // MARK: Public

  public var eIDRequestExternalViewProvider: Factory<(any NavigationViewProviding<EIDRequestExternalDestination>)?> {
    self { nil }
  }

  // MARK: Internal

  var scanDocumentViewModel: Factory<ScanDocumentViewModel> {
    self { ScanDocumentViewModel() }
  }

  var scanDocumentSubmitViewModel: ParameterFactory<ScanDocumentOutput, ScanDocumentSubmitViewModel> {
    self { ScanDocumentSubmitViewModel(scanDocumentOutput: $0) }
  }

  var scanDocumentImageOverviewViewModel: ParameterFactory<ScanResultEntryImage, ScanDocumentImageOverviewViewModel> {
    self { ScanDocumentImageOverviewViewModel(image: $0) }
  }

  var cameraAccessibilityFeedback: Factory<CameraAccessibilityFeedbackProtocol> {
    self { CameraAccessibilityFeedback() }
  }

  var walletPairingAccessibilityFeedback: Factory<WalletPairingAccessibilityFeedbackProtocol> {
    self { WalletPairingAccessibilityFeedback() }
  }

  var cameraOffDebounceDuration: Factory<Duration> {
    self { .seconds(4) }
  }

  var recordDocumentViewModel: Factory<RecordDocumentViewModel> {
    self { RecordDocumentViewModel() }
  }

  var recordSelfieViewModel: Factory<RecordSelfieViewModel> {
    self { RecordSelfieViewModel() }
  }

  var queueInformationViewModel: ParameterFactory<Date, QueueInformationViewModel> {
    self { QueueInformationViewModel(onlineSessionStartDate: $0) }
  }

  var walletPairingViewModel: ParameterFactory<String, WalletPairingViewModel> {
    self { WalletPairingViewModel(caseId: $0) }
  }

  var walletPairingListViewModel: ParameterFactory<String, WalletPairingListViewModel> {
    self { WalletPairingListViewModel(caseId: $0) }
  }

  var avIdentityCheckViewModel: ParameterFactory<String, AVIdentityCheckViewModel> {
    self { AVIdentityCheckViewModel(caseId: $0) }
  }

  var legalRepresentantViewModel: Factory<LegalRepresentantViewModel> {
    self { LegalRepresentantViewModel() }
  }

  var legalRepresentantConsentViewModel: ParameterFactory<String, LegalRepresentantConsentViewModel> {
    self { LegalRepresentantConsentViewModel(caseId: $0) }
  }

  var legalRepresentantVerificationViewModel: ParameterFactory<String, LegalRepresentantVerificationViewModel> {
    self { LegalRepresentantVerificationViewModel(caseId: $0) }
  }

  var legalRepresentantQRCodeViewModel: ParameterFactory<String, LegalRepresentantQRCodeViewModel> {
    self { LegalRepresentantQRCodeViewModel(caseId: $0) }
  }

  var walletPairingOfferViewModel: ParameterFactory<(Void) -> Void, WalletPairingOfferViewModel> {
    self { WalletPairingOfferViewModel($0) }
  }

  var legalRepresentantConsentStateViewModel: ParameterFactory<RequestCaseViewState, LegalRepresentantConsentStateViewModel> {
    self { LegalRepresentantConsentStateViewModel(state: $0) }
  }

  var documentSelectionViewModel: Factory<DocumentSelectionViewModel> {
    self { DocumentSelectionViewModel() }
  }

  var chipSymbolConfirmationViewModel: ParameterFactory<DocumentSelection, ChipSymbolConfirmationViewModel> {
    self { ChipSymbolConfirmationViewModel(documentSelection: $0) }
  }

  var onSiteProcessIntroductionViewModel: ParameterFactory<DocumentSelection, OnSiteProcessIntroductionViewModel> {
    self { OnSiteProcessIntroductionViewModel(documentSelection: $0) }
  }

  var swissPassportDocumentSectionViewModel: ParameterFactory<DocumentSelection, SwissPassportDocumentSectionViewModel> {
    self { SwissPassportDocumentSectionViewModel(documentSelection: $0) }
  }

  var onSiteProcessViewModel: ParameterFactory<DocumentSelection, OnSiteProcessViewModel> {
    self { OnSiteProcessViewModel(documentSelection: $0) }
  }

  var setupViewModel: Factory<SetupViewModel> {
    self {
      #if targetEnvironment(simulator)
      MockSetupViewModel()
      #else
      SetupViewModel()
      #endif
    }
  }

  var nfcScanViewModel: Factory<NFCScanViewModel> {
    self { NFCScanViewModel() }
  }

  var submitEIDRequestFilesViewModel: Factory<SubmitEIDRequestFilesViewModel> {
    self { SubmitEIDRequestFilesViewModel() }
  }

  var nfcScanResultViewModel: ParameterFactory<AVBeamPackageResult, NFCScanResultViewModel> {
    self { NFCScanResultViewModel(package: $0) }
  }

  var eidRequestFlowCoordinator: Factory<EIDRequestFlowCoordinatorProtocol> {
    self { EIDRequestFlowCoordinator() }.singleton
  }

  var pushPermissionViewModel: ParameterFactory<EIDRequestCase, PushPermissionViewModel> {
    self { PushPermissionViewModel($0) }
  }
}

extension Container {
  public var avBeam: Factory<AVBeamProtocol> {
    self { AVBeam() }.singleton
  }

  public var avBeamAppID: Factory<String> {
    self { "2NG6YF3PM2.ch.admin.foitt.swiyu" }
  }
}

extension Container {

  // MARK: Public

  public var recordDocumentTimeout: Factory<TimeInterval> {
    self { 10 }
  }

  public var recordSelfieTimeout: Factory<TimeInterval> {
    self { 10 }
  }

  public var isEIDRequestFeatureEnabled: Factory<Bool> {
    self { false }
  }

  public var sidBaseUrl: Factory<URL> {
    self {
      guard let url = URL(string: "https://www.sid.admin.ch/sid-web/") else {
        fatalError("No valid URL for SID url")
      }
      return url
    }
  }

  public var avBaseUrl: Factory<URL> {
    self {
      guard let url = URL(string: "https://av.admin.ch/") else {
        fatalError("No valid URL for SID url")
      }
      return url
    }
  }

  public var avSocketUrl: Factory<URL> {
    self {
      guard let url = URL(string: "wss://av.admin.ch/nfc/ws2/validate") else {
        fatalError("No valid socket URL for AV")
      }
      return url
    }
  }

  public var getEIDRequestCaseListUseCase: Factory<GetEIDRequestCaseListUseCaseProtocol> {
    self { GetEIDRequestCaseListUseCase() }
  }

  public var updateEIDRequestCaseStatusUseCase: Factory<UpdateEIDRequestCaseStatusUseCaseProtocol> {
    self { UpdateEIDRequestCaseStatusUseCase() }
  }

  public var deleteEIDRequestCaseUseCase: Factory<DeleteEIDRequestCaseUseCaseProtocol> {
    self { DeleteEIDRequestCaseUseCase() }
  }

  public var updatePushTokenUseCase: Factory<UpdatePushTokenUseCaseProtocol> {
    self { UpdatePushTokenUseCase() }
  }

  // MARK: Internal

  var maxFailedNFCScanAttempts: Factory<Int> {
    self { 3 }
  }

  var applyEIDRequestUseCase: Factory<ApplyEIDRequestUseCaseProtocol> {
    #if targetEnvironment(simulator)
    self { MockApplyEIDRequestUseCase() }
    #else
    self { ApplyEIDRequestUseCase() }
    #endif
  }

  var saveEIDRequestFilesUseCase: Factory<SaveEIDRequestFilesUseCaseProtocol> {
    self { SaveEIDRequestFilesUseCase() }
  }

  var sidAllowedFiles: Factory<[String]> {
    self {
      [
        "fullFrameFirstPage.png",
        "fullFrameSecondPage.png",
        "video.mp4",
        "document.mp4",
        "mobile-result.xml",
        "mobile-result.json",
        "metadata.bin",
      ]
    }
  }

  var sidFilenameMap: Factory<[String: String?]> {
    self {
      [
        "fullFrameFirstPage.png": nil,
        "fullFrameSecondPage.png": nil,
        "video.mp4": nil,
        "docRecVideo.mp4": "document.mp4",
        "result.xml": "mobile-result.xml",
        "result.json": "mobile-result.json",
        "metadata.bin": nil,
      ]
    }
  }

  var scanDelay: Factory<UInt64> {
    self { 1_500_000_000 }
      .context(.test) { 10 }
  }

  var sdkInitializationTimeout: Factory<UInt64> {
    self { 10_000_000_000 }
  }

  var submitEIDRequestFileUseCase: Factory<SubmitEIDRequestFileUseCaseProtocol> {
    self { SubmitEIDRequestFileUseCase() }
  }

  var submitEIDRequestUseCase: Factory<SubmitEIDRequestUseCaseProtocol> {
    self { SubmitEIDRequestUseCase() }
  }

  var getEIDRequestCaseFilesUseCase: Factory<GetEIDRequestCaseFilesUseCaseProtocol> {
    self { GetEIDRequestCaseFilesUseCase() }
  }

  var eidRequestContext: Factory<EIDRequestContext> {
    self { EIDRequestContext() }.shared
  }

  var validateDeviceSecurityRequirementsUseCase: Factory<ValidateDeviceSecurityRequirementsUseCaseProtocol> {
    self { ValidateDeviceSecurityRequirementsUseCase() }
  }

  var fetchEIDRequestCaseUseCase: Factory<FetchEIDRequestCaseUseCaseProtocol> {
    self { FetchEIDRequestCaseUseCase() }
  }

  var deleteEIDRequestCaseFileUseCase: Factory<DeleteEIDRequestCaseFileUseCaseProtocol> {
    self { DeleteEIDRequestCaseFileUseCase() }
  }

  var eIDRequestResponseDecoder: Factory<JSONDecoder> {
    self {
      JSONDecoder(dateDecodingStrategy: .formatted(DateFormatter(format: "yyyy-MM-dd")))
    }
  }

  var sidRepository: Factory<SIDRepositoryProtocol> {
    self { SIDRepository() }
  }

  var avRepository: Factory<AVRepositoryProtocol> {
    self { AVRepository() }
  }

  var eIDRequestCaseRepository: Factory<EIDRequestCaseRepositoryProtocol> {
    self { EIDRequestCaseRepository() }
  }

  var requestCasePriorityOrder: Factory<[EIDRequestStatus.State]> {
    self { [
      .autoVerification,
      .issuing,
      .closed,
      .readyForOnlineSession,
      .inTargetWalletPairing,
      .readyForFinalEntitlementCheck,
      .inQueue,
      .refused,
      .expired,
      .cancelled,
      .agentReview,
    ] }
  }

  var getLegalRepresentantVerificationQRCodeUseCase: Factory<GetLegalRepresentantVerificationQRCodeUseCaseProtocol> {
    self { GetLegalRepresentantVerificationQRCodeUseCase() }
  }

  var getLegalRepresentantAuthorizationRequestContextUseCase: Factory<GetLegalRepresentantAuthorizationRequestContextUseCaseProtocol> {
    self { GetLegalRepresentantAuthorizationRequestContextUseCase() }
  }

  var validateAttestationsUseCase: Factory<ValidateAttestationsUseCaseProtocol> {
    self { ValidateAttestationsUseCase() }
  }

  var startOnlineSessionUseCase: Factory<StartOnlineSessionUseCaseProtocol> {
    self { StartOnlineSessionUseCase() }
  }

  var fetchWalletPairingOfferUseCase: Factory<FetchWalletPairingOfferUseCaseProtocol> {
    self {
      FetchWalletPairingOfferUseCase()
    }
  }

  var pairWalletUseCase: Factory<PairWalletUseCaseProtocol> {
    self { PairWalletUseCase() }
  }

  var fetchWalletPairingStateUseCase: Factory<FetchWalletPairingStateUseCaseProtocol> {
    self {
      FetchWalletPairingStateUseCase()
    }
  }

  var fetchEIDRequestStatusUseCase: Factory<FetchEIDRequestStatusUseCaseProtocol> {
    self { FetchEIDRequestStatusUseCase() }
  }

  var startAutoVerificationUseCase: Factory<StartAutoVerificationUseCaseProtocol> {
    self { StartAutoVerificationUseCase() }
  }

  var walletPairingDateFormatter: Factory<DateFormatter> {
    self { DateFormatter(format: "dd.MM.yyyy HH:mm") }
  }

  var legalRepresentantVerificationService: Factory<LegalRepresentantVerificationServiceProtocol> {
    self { LegalRepresentantVerificationService() }
  }

  var avBeamNFCService: Factory<AVBeamNFCServiceProtocol> {
    self { AVBeamNFCService() }
  }

  var avBeamNFCConfigurator: Factory<AVBeamNFCConfiguratorProtocol> {
    self { AVBeamNFCConfigurator() }
  }

  var fetchNFCScanResultUseCase: Factory<FetchNFCScanResultUseCaseProtocol> {
    self { FetchNFCScanResultUseCase() }
  }

  var updateEIDRequestCaseFilesUseCase: Factory<UpdateEIDRequestCaseFilesUseCaseProtocol> {
    self { UpdateEIDRequestCaseFilesUseCase() }
  }

  var compareScanDocumentOutputUseCase: Factory<CompareScanDocumentOutputUseCaseProtocol> {
    self { CompareScanDocumentOutputUseCase() }
  }

  var registerPushTokenUseCase: Factory<RegisterPushTokenUseCaseProtocol> {
    self { RegisterPushTokenUseCase() }
  }

  var saveWalletPairingIdUseCase: Factory<SaveWalletPairingIdUseCaseProtocol> {
    self { SaveWalletPairingIdUseCase() }
  }

  var compareWalletPairingUseCase: Factory<CompareWalletPairingUseCaseProtocol> {
    self { CompareWalletPairingUseCase() }
  }

  var cancelRequestCaseUseCase: Factory<CancelRequestCaseUseCaseProtocol> {
    self { CancelRequestCaseUseCase() }
  }

  var resetRequestCasePairingUseCase: Factory<ResetRequestCasePairingUseCaseProtocol> {
    self { ResetRequestCasePairingUseCase() }
  }

  var isNFCChipAvailableUseCase: Factory<IsNFCChipAvailableUseCaseProtocol> {
    self { IsNFCChipAvailableUseCase() }
  }
}

// MARK: - UseCases (main actor)

@MainActor
extension Container {

  var updateInputFileUseCase: Factory<UpdateInputFileUseCaseProtocol> {
    self { UpdateInputFileUseCase() }
  }

  var enablePushNotificationsUseCase: Factory<EnablePushNotificationsUseCaseProtocol> {
    self { EnablePushNotificationsUseCase() }
  }

}

@MainActor
extension Container {

  // MARK: Public

  public var requestCasePollingManager: Factory<RequestCasePollingProtocol> {
    self { RequestCasePollingManager() }
  }

  // MARK: Internal

  var walletPairingPollingManager: Factory<WalletPairingPollingProtocol> {
    self { WalletPairingPollingManager() }
  }

  var recordingStateManager: Factory<RecordingStateProtocol> {
    self { RecordingStateManager() }
  }

}
