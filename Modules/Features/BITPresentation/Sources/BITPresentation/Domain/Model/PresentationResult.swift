import BITCore
import BITOpenID

public enum PresentationResult: Equatable, Hashable {
  case dataTransmitted(PresentationResponse?)
  case deny(PresentationResponse?)
  case error(AppErrorEvent)

  var presentationResponse: PresentationResponse? {
    switch self {
    case .dataTransmitted(let presentationResponse),
         .deny(let presentationResponse):
      presentationResponse
    case .error:
      nil
    }
  }
}
