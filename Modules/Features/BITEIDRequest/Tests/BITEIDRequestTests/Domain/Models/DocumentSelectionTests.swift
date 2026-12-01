import Testing
@testable import BITEIDRequest
@testable import BITEIDRequestShared

struct DocumentSelectionTests {

  @Test(arguments: [
    (DocumentSelection.passport, IdentityType.passport),
    (.identityCard, .identityCard),
    (.euEftaResidentPermit, .foreignerPermit),
    (.nonEuEftaResidentPermit, .foreignerPermit),
  ])
  func identityType(documentSelection: DocumentSelection, expected: IdentityType) {
    #expect(documentSelection.identityType == expected)
  }

  @Test(arguments: [
    (DocumentSelection.passport, IdDocumentNFCCapability.always),
    (.identityCard, .maybe),
    (.euEftaResidentPermit, .never),
    (.nonEuEftaResidentPermit, .maybe),
  ])
  func nfcCapability(documentSelection: DocumentSelection, expected: IdDocumentNFCCapability) {
    #expect(documentSelection.nfcCapability == expected)
  }

  @Test(arguments: [
    (DocumentSelection.passport, false),
    (.identityCard, true),
    (.euEftaResidentPermit, false),
    (.nonEuEftaResidentPermit, false),
  ])
  func isPassportBypassAvailable(documentSelection: DocumentSelection, expected: Bool) {
    #expect(documentSelection.isPassportBypassAvailable == expected)
  }
}
