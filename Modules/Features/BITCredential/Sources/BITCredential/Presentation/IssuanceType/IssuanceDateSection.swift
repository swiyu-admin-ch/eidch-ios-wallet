import BITTheming
import SwiftUI

struct IssuanceDateSection: View {

  // MARK: Lifecycle

  init(sectionTitle: String? = nil, cellTitle: String, date: String) {
    self.sectionTitle = sectionTitle
    self.cellTitle = cellTitle
    self.date = date
  }

  // MARK: Internal

  var body: some View {
    SectionView(title: sectionTitle) {
      KeyValueCell(key: cellTitle, value: date)
    }
    .groupedRowBackground()
  }

  // MARK: Private

  private let sectionTitle: String?
  private let cellTitle: String
  private let date: String

}
