import BITTheming
import SwiftUI

// MARK: - NonComplianceFormFieldHint

enum NonComplianceFormFieldHint: Equatable {

  case info(String)
  case error(String)

  // MARK: Internal

  var message: String {
    switch self {
    case .error(let message),
         .info(let message): message
    }
  }

  var color: Color {
    switch self {
    case .error: ThemingAssets.Brand.Bright.swissRedLabel.swiftUIColor
    case .info: ThemingAssets.Label.secondary.swiftUIColor
    }
  }
}
