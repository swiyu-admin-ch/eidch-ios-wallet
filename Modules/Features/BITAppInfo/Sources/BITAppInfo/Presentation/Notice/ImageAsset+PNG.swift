import UIKit

extension ImageAsset {
  var darkPngData: Data? {
    image(compatibleWith: UITraitCollection(userInterfaceStyle: .dark)).pngData()
  }

  var lightPngData: Data? {
    image(compatibleWith: UITraitCollection(userInterfaceStyle: .light)).pngData()
  }
}
