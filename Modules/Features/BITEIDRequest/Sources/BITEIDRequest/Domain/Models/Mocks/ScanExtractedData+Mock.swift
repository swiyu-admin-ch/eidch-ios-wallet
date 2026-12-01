#if DEBUG
import Foundation
@testable import BITCore

extension ScanExtractedData: Mockable {
  static let sample: ScanExtractedData = Mocker.decode(fromFile: "nfc-scan-result-json", bundle: Bundle.module)
  static let sampleData: Data = Mocker.getData(fromFile: "nfc-scan-result-json", bundle: Bundle.module) ?? Data()
  static let incompleteSampleData: Data = Mocker.getData(fromFile: "nfc-scan-result-json-incomplete", bundle: Bundle.module) ?? Data()

  static func mock(documentNumber: String, nfc: ScanExtractedData.Step.NFC? = nil, nfcPrediction: ScanExtractedData.Step.NFCPrediction? = nil) -> ScanExtractedData {
    ScanExtractedData(
      steps: [
        ScanExtractedData.Step(
          nfc: nfc,
          summary: ScanExtractedData.Step.Summary(
            documentNumber: documentNumber,
            firstName: "John",
            lastName: "Doe",
            dateOfExpiry: "2034-12-12"),
          nfcPrediction: nfcPrediction),
      ])
  }

  static func mockData(documentNumber: String, nfc: ScanExtractedData.Step.NFC? = nil, nfcPrediction: ScanExtractedData.Step.NFCPrediction? = nil) -> Data {
    (try? JSONEncoder().encode(mock(documentNumber: documentNumber, nfc: nfc, nfcPrediction: nfcPrediction))) ?? Data()
  }
}
#endif
