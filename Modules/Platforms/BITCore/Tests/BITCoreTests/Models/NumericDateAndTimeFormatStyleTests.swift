import FactoryKit
import FactoryTesting
import Foundation
import Testing
@testable import BITCore

@Suite(.container)
struct NumericDateAndTimeFormatStyleTests {

  // MARK: Internal

  @Test
  func format_usesPreferredUserLocale() {
    Container.shared.preferredUserLocales.register { ["de-CH"] }

    #expect(date.formatted(.numericDateAndTime) == "04.02.2026 | 15:07")
  }

  // MARK: Private

  private var date: Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .current

    guard let date = calendar.date(from: DateComponents(year: 2026, month: 2, day: 4, hour: 15, minute: 7)) else {
      fatalError("Test date should be valid")
    }

    return date
  }

}
