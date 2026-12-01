import FactoryKit
import Foundation

// MARK: - NumericDateAndTimeFormatStyle

public struct NumericDateAndTimeFormatStyle: FormatStyle, Sendable {

  // MARK: Lifecycle

  public init() {}

  // MARK: Public

  public func format(_ value: Date) -> String {
    let locale = Container.shared.currentLocale()
    let date = value.formatted(
      .dateTime
        .locale(locale)
        .year(.defaultDigits)
        .month(.twoDigits)
        .day(.twoDigits))
    let time = value.formatted(
      .dateTime
        .locale(locale)
        .hour(.twoDigits(amPM: .abbreviated))
        .minute(.twoDigits))
    return "\(date) | \(time)"
  }

}

extension FormatStyle where Self == NumericDateAndTimeFormatStyle {
  public static var numericDateAndTime: Self {
    NumericDateAndTimeFormatStyle()
  }
}
