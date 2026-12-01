import Foundation
import SwiftUI

// MARK: - Toast

public struct Toast: Equatable {

  // MARK: Lifecycle

  public init(_ message: String) {
    self.message = message
  }

  // MARK: Public

  public let message: String

  struct Config {
    let foregroundColor: Color
    let backgroundColor: Color
    let duration: TimeInterval?
    let position: ToastPosition
    let verticalPadding: Double
    let dismissOnTap: Bool
  }
}

// MARK: - View + toast

extension View {

  public func toast(
    _ toast: Binding<Toast?>,
    verticalPadding: CGFloat = .x10,
    position: ToastPosition = .bottom,
    type: ToastType = .success,
    dismissOnTap: Bool = true,
    duration: TimeInterval? = 3)
    -> some View
  {
    let config = Toast.Config(
      foregroundColor: type.foregroundColor,
      backgroundColor: type.backgroundColor,
      duration: duration,
      position: position,
      verticalPadding: verticalPadding,
      dismissOnTap: dismissOnTap)

    return ZStack {
      self
      ToastView(toast: toast, config: config)
    }
  }
}
