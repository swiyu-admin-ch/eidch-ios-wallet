import BITCredentialShared
import BITOpenID
import Spyable

// MARK: - SubmitPresentationEvent

public enum SubmitPresentationEvent: Equatable, Sendable {
  case progress(Double?)
  case success(PresentationResponse?)
}

// MARK: - SubmitPresentationUseCaseProtocol

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol SubmitPresentationUseCaseProtocol: Sendable {
  func execute(context: AuthorizationRequestContext) -> AsyncThrowingStream<SubmitPresentationEvent, Error>
}
