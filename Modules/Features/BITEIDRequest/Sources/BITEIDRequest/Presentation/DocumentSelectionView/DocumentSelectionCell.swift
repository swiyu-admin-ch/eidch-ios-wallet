import BITL10n
import BITTheming
import Foundation
import SwiftUI

// MARK: - DocumentSelectionCell

struct DocumentSelectionCell: View {

  // MARK: Lifecycle

  init(image: Image, name: String, note: String? = nil, isRecommended: Bool = false, didSelect: @escaping () -> Void) {
    self.image = image
    self.name = name
    self.note = note
    self.isRecommended = isRecommended
    self.didSelect = didSelect
  }

  // MARK: Internal

  var body: some View {
    ProgrammaticNavigationCell(didSelect: didSelect) {
      HStack(spacing: .x4) {
        image
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(width: 80)
          .frame(minHeight: 69)
          .accessibilityHidden(true)

        VStack(alignment: .leading, spacing: .x1) {
          if isRecommended {
            Badge(label: L10n.eidRequestDocumentSelectionRecommendedBody)
              .badgeType(.filled(.success))
          }

          Text(name)
            .font(.custom.body)
            .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)

          if let note {
            Text(note)
              .font(.custom.footnote)
              .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
          }
        }
        .multilineTextAlignment(.leading)
      }
    }
    .accessibilityElement(children: .combine)
  }

  // MARK: Private

  private let image: Image
  private let name: String
  private let note: String?
  private let isRecommended: Bool
  private let didSelect: () -> Void

}
