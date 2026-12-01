import SwiftUI

public enum ToastType {
  case success
  case error
  case info

  var foregroundColor: Color {
    switch self {
    case .error: ThemingAssets.Brand.Bright.swissRedLabel.swiftUIColor
    case .success: ThemingAssets.Brand.Bright.firGreenLabel.swiftUIColor
    case .info: ThemingAssets.Label.primary.swiftUIColor
    }
  }

  var backgroundColor: Color {
    switch self {
    case .error: ThemingAssets.Brand.Bright.swissRed.swiftUIColor
    case .success: ThemingAssets.Brand.Bright.firGreen.swiftUIColor
    case .info: ThemingAssets.Background.tertiary.swiftUIColor
    }
  }
}
