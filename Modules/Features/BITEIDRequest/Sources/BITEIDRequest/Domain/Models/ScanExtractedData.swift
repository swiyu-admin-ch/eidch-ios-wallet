import Foundation

struct ScanExtractedData: Codable {
  struct Step: Codable, Sendable {

    // MARK: Internal

    struct Summary: Codable, Sendable {
      let documentNumber: String
      let firstName: String
      let lastName: String
      let dateOfExpiry: String
    }

    struct NFC: Codable {
      struct Image: Codable {
        let faceImagePath: String

        private enum CodingKeys: String, CodingKey {
          case faceImagePath = "face_image_path"
        }
      }

      let images: [Image]
    }

    struct NFCPrediction: Codable {
      let nfcState: NFCState

      private enum CodingKeys: String, CodingKey {
        case nfcState = "has_nfc"
      }

      enum NFCState: String, Codable {
        case present = "yes"
        case unsure
        case noData = "no_data"
        case absent = "no"
      }
    }

    let nfc: NFC?
    let summary: Summary
    let nfcPrediction: NFCPrediction?

    // MARK: Private

    private enum CodingKeys: String, CodingKey {
      case nfc
      case summary
      case nfcPrediction = "nfc_prediction"
    }

  }

  let steps: [Step]
}
