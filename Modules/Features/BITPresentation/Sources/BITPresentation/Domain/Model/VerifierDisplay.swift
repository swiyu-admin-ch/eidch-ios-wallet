import BITCore
import BITCredential
import BITNonCompliance
import FactoryKit
import Foundation

// MARK: - VerifierDisplay

struct VerifierDisplay: Equatable {

  // MARK: Lifecycle

  init(name: String?, locale: UserLocale? = nil, logo: Data?, isCheckApp: Bool, actorCompliance: ActorCompliance = .compliant) {
    self.name = name
    self.locale = locale
    self.logo = logo
    self.isCheckApp = isCheckApp
    self.actorCompliance = actorCompliance
  }

  // MARK: Internal

  var name: String?
  var locale: UserLocale?
  var logo: Data?
  var isCheckApp: Bool
  var actorCompliance: ActorCompliance

}

#if DEBUG
extension VerifierDisplay {
  struct Mock {
    static let sample = VerifierDisplay(name: "Verifier", logo: nil, isCheckApp: false)
  }
}
#endif
