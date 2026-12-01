import BITLocalAuthentication
import Foundation
import Spyable

@Spyable(behindPreprocessorFlag: "DEBUG")
public protocol ContextManagerProtocol {
  func setCredential(_ data: Data, context: LAContextProtocol) throws
}
