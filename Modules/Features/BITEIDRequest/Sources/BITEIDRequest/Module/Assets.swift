// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#elseif os(tvOS) || os(watchOS)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif

/// Deprecated typealiases
@available(*, deprecated, renamed: "ImageAsset.Image", message: "This typealias will be removed in SwiftGen 7.0")
typealias AssetImageTypeAlias = ImageAsset.Image

// MARK: - Assets

// swiftlint:disable superfluous_disable_command file_length implicit_return

// swiftlint:disable identifier_name line_length nesting type_body_length type_name
enum Assets {
  enum Camera {
    static let idBack = ImageAsset(name: "Camera/id-back")
    static let idFront = ImageAsset(name: "Camera/id-front")
    static let passportBack = ImageAsset(name: "Camera/passport-back")
    static let passportFront = ImageAsset(name: "Camera/passport-front")
  }

  static let camera = ImageAsset(name: "Camera")
  static let cameraRotate = ImageAsset(name: "CameraRotate")
  static let card = ImageAsset(name: "Card")
  static let check = ImageAsset(name: "Check")
  static let checkmark = ImageAsset(name: "Checkmark")
  static let chip = ImageAsset(name: "Chip")
  static let closeCircle = ImageAsset(name: "CloseCircle")
  static let eidRequestCaseIcon = ImageAsset(name: "EIDRequestCaseIcon")
  static let emergency = ImageAsset(name: "Emergency")
  static let error = ImageAsset(name: "Error")
  static let face = ImageAsset(name: "Face")
  static let globe = ImageAsset(name: "Globe")
  static let hand = ImageAsset(name: "Hand")
  static let idCard = ImageAsset(name: "IDCard")
  static let idCheck = ImageAsset(name: "IDCheck")
  static let legitimationCard = ImageAsset(name: "LegitimationCard")
  static let nfc = ImageAsset(name: "Nfc")
  static let nfcFailure = ImageAsset(name: "NfcFailure")
  static let noChipPassport = ImageAsset(name: "NoChipPassport")
  static let office = ImageAsset(name: "Office")
  static let passport = ImageAsset(name: "Passport")
  static let person = ImageAsset(name: "Person")
  static let phone = ImageAsset(name: "Phone")
  static let questionMark = ImageAsset(name: "QuestionMark")
  static let scanDocumentPreview = ImageAsset(name: "ScanDocumentPreview")
  static let selfieOverlay = ImageAsset(name: "Selfie Overlay")
  static let selfie = ImageAsset(name: "Selfie")
  static let shield = ImageAsset(name: "Shield")
  static let swissIDCard = ImageAsset(name: "Swiss ID Card")
  static let swissFlag = ImageAsset(name: "SwissFlag")
  static let tick = ImageAsset(name: "Tick")
  static let timer = ImageAsset(name: "Timer")
  static let walletPairing = ImageAsset(name: "WalletPairing")
  static let blurry = ImageAsset(name: "blurry")
  static let cameraSlash = ImageAsset(name: "camera.slash")
  static let documentSlash = ImageAsset(name: "document.slash")
  static let foreignerCardChip = ImageAsset(name: "foreigner-card-chip")
  static let foreignerEueftaPermit = ImageAsset(name: "foreigner-euefta-permit")
  static let foreignerNonEueftaPermit = ImageAsset(name: "foreigner-non-euefta-permit")
  static let idcardChip = ImageAsset(name: "idcard-chip")
  static let persons = ImageAsset(name: "persons")
  static let reflections = ImageAsset(name: "reflections")
  static let scanDocument = ImageAsset(name: "scan.document")
  static let scanFaceSlash = ImageAsset(name: "scan.face.slash")
  static let scanPassport = ImageAsset(name: "scan.passport")
  static let unknown = ImageAsset(name: "unknown")
  static let videoSlash = ImageAsset(name: "video.slash")
}

// MARK: - ImageAsset

// swiftlint:enable identifier_name line_length nesting type_body_length type_name

struct ImageAsset: Sendable {
  #if os(macOS)
  typealias Image = NSImage
  #elseif os(iOS) || os(tvOS) || os(watchOS)
  typealias Image = UIImage
  #endif

  fileprivate(set) var name: String

  @available(iOS 8.0, tvOS 9.0, watchOS 2.0, macOS 10.7, *)
  var image: Image {
    let bundle = BundleToken.bundle
    #if os(iOS) || os(tvOS)
    let image = Image(named: name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    let name = NSImage.Name(name)
    let image = (bundle == .main) ? NSImage(named: name) : bundle.image(forResource: name)
    #elseif os(watchOS)
    let image = Image(named: name)
    #endif
    guard let result = image else {
      fatalError("Unable to load image asset named \(name).")
    }
    return result
  }

  #if canImport(SwiftUI)
  @available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
  var swiftUIImage: SwiftUI.Image {
    SwiftUI.Image(asset: self)
  }
  #endif

  #if os(iOS) || os(tvOS)
  @available(iOS 8.0, tvOS 9.0, *)
  func image(compatibleWith traitCollection: UITraitCollection) -> Image {
    let bundle = BundleToken.bundle
    guard let result = Image(named: name, in: bundle, compatibleWith: traitCollection) else {
      fatalError("Unable to load image asset named \(name).")
    }
    return result
  }
  #endif

}

extension ImageAsset.Image {
  @available(iOS 8.0, tvOS 9.0, watchOS 2.0, *)
  @available(
    macOS,
    deprecated,
    message: "This initializer is unsafe on macOS, please use the ImageAsset.image property")
  convenience init?(asset: ImageAsset) {
    #if os(iOS) || os(tvOS)
    let bundle = BundleToken.bundle
    self.init(named: asset.name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    self.init(named: NSImage.Name(asset.name))
    #elseif os(watchOS)
    self.init(named: asset.name)
    #endif
  }
}

#if canImport(SwiftUI)
@available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
extension SwiftUI.Image {
  init(asset: ImageAsset) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle)
  }

  init(asset: ImageAsset, label: Text) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle, label: label)
  }

  init(decorative asset: ImageAsset) {
    let bundle = BundleToken.bundle
    self.init(decorative: asset.name, bundle: bundle)
  }
}
#endif

// MARK: - BundleToken

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}

// swiftlint:enable convenience_type
