import BITCredential
import BITCredentialShared
import Foundation

extension PresentationRecord {
  init(context: AuthorizationRequestContext, presentedItem: BundleItem) {
    self.init(
      verifierDid: context.authorizationRequest.clientIdentifier.clientId,
      batchItemIds: [presentedItem.id],
      requestObject: Data(context.authorizationRequestJWS.rawJWS.utf8),
      complianceStatement: context.nonComplianceStatement)
  }
}
