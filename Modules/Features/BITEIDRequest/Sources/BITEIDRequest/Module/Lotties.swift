// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import BITTheming
import Foundation

// MARK: - Lotties

@MainActor
enum Lotties {
  static let confirmIdentity = LottieView(animationFile: "confirm-identity-light", darkModeFile: "confirm-identity-dark", in: BundleToken.bundle)
  static let nfcReadId = LottieView(animationFile: "nfc-read-id-light", darkModeFile: "nfc-read-id-dark", in: BundleToken.bundle)
  static let nfcReadPass = LottieView(animationFile: "nfc-read-pass-light", darkModeFile: "nfc-read-pass-dark", in: BundleToken.bundle)
  static let nfcReadPermit = LottieView(animationFile: "nfc-read-permit-light", darkModeFile: "nfc-read-permit-dark", in: BundleToken.bundle)
  static let recordDoc = LottieView(animationFile: "record-doc-light", darkModeFile: "record-doc-dark", in: BundleToken.bundle)
  static let recordPass = LottieView(animationFile: "record-pass-light", darkModeFile: "record-pass-dark", in: BundleToken.bundle)
  static let scanDocBack = LottieView(animationFile: "scan-doc-back-light", darkModeFile: "scan-doc-back-dark", in: BundleToken.bundle)
  static let scanDocFront = LottieView(animationFile: "scan-doc-front-light", darkModeFile: "scan-doc-front-dark", in: BundleToken.bundle)
  static let scanDocPass1 = LottieView(animationFile: "scan-doc-pass-1-light", darkModeFile: "scan-doc-pass-1-dark", in: BundleToken.bundle)
}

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
