import BITCredential
import BITCredentialShared
import BITOpenID
import BITPresentation
import FactoryKit
import Foundation
import NavigatorUI

@MainActor
extension Container {

  // MARK: Public

  // MARK: - Routing

  public var invitationRouter: Factory<InvitationRouter> {
    self { InvitationRouter() }
  }

  // MARK: Internal

  // MARK: - Credential offer

  var credentialOfferViewModel: ParameterFactory<VerifiableCredential, CredentialOfferViewModel> {
    self { CredentialOfferViewModel(credential: $0) }
  }

  // MARK: - Camera

  var cameraViewModel: Factory<CameraViewModel> {
    self { CameraViewModel() }
  }

  var invitationProcessingViewModel: ParameterFactory<(url: URL, origin: InvitationOrigin), InvitationProcessingViewModel> {
    self { InvitationProcessingViewModel(url: $0, origin: $1) }
  }

  var transactionCodeViewModel: ParameterFactory<(context: CredentialIssuanceContext, transactionCode: TransactionCode, onCompletion: Callback<TransactionCodeResult>), TransactionCodeViewModel> {
    self { TransactionCodeViewModel(context: $0, transactionCode: $1, onCompletion: $2.handler) }
  }

  var proximityEngagementViewModel: Factory<ProximityEngagementViewModel> {
    self { ProximityEngagementViewModel() }
  }

  var accessibilityFeedback: Factory<InvitationAccessibilityFeedbackProtocol> {
    self { InvitationAccessibilityFeedback() }
  }

  var processInvitationUseCase: Factory<ProcessInvitationUseCaseProtocol> {
    self { ProcessInvitationUseCase() }
  }

  var parseInvitationUseCase: Factory<ParseInvitationUseCaseProtocol> {
    self { ParseInvitationUseCase() }
  }

  var issueCredentialUseCase: Factory<IssueCredentialUseCaseProtocol> {
    self { IssueCredentialUseCase() }
  }

  var processProximityEngagementUseCase: Factory<ProcessProximityEngagementUseCaseProtocol> {
    self { ProcessProximityEngagementUseCase() }
  }
}

extension Container {

  // MARK: Public

  public var fetchAuthorizationRequestUseCase: Factory<FetchAuthorizationRequestUseCaseProtocol> {
    self { FetchAuthorizationRequestUseCase() }
  }

  public var startProximityEngagementUseCase: Factory<StartProximityEngagementUseCaseProtocol> {
    self { StartProximityEngagementUseCase() }
  }

  public var invitationExternalViewProvider: Factory<(any NavigationViewProviding<InvitationExternalDestinations>)?> {
    self { nil }
  }

  // MARK: Internal

  var invitationErrorMapper: Factory<InvitationErrorMapping> {
    self { InvitationErrorMapper() }
  }

  var requestBluetoothPermissionUseCase: Factory<RequestBluetoothPermissionUseCaseProtocol> {
    self { RequestBluetoothPermissionUseCase() }
  }

  var getCredentialsCountUseCase: Factory<GetCredentialsCountUseCaseProtocol> {
    self { GetCredentialsCountUseCase() }
  }

  var repeatedCodeIgnoreInterval: Factory<Duration> {
    self { .seconds(5) }
  }

  var scannerDelay: Factory<Duration> {
    self { .seconds(2) }
  }

  var announcementDelay: Factory<Duration> {
    self { .seconds(5) }
  }
}
