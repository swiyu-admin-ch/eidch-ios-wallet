import BITCore
import Foundation

// MARK: - NonComplianceFormViewState

enum NonComplianceFormViewState: Equatable {
  case result(Result)
  case final

  struct Result: Equatable, Changeable {
    var actorImage: Data?
    var actorName: String?
    var isSendingEnabled: Bool
    var validations: [NonComplianceFormField: NonComplianceFormFieldValidation]
  }
}

#if DEBUG
extension NonComplianceFormViewState {
  struct Mock {
    static var resultValid: NonComplianceFormViewState {
      .result(NonComplianceFormViewState.Result(
        actorImage: nil,
        actorName: "Alpenblick Getränke AG",
        isSendingEnabled: true,
        validations: [:]))
    }

    static var resultInvalid: NonComplianceFormViewState {
      .result(NonComplianceFormViewState.Result(
        actorImage: nil,
        actorName: "Alpenblick Getränke AG",
        isSendingEnabled: false,
        validations: [.description: .tooShort, .email: .malformed]))
    }
  }
}
#endif
