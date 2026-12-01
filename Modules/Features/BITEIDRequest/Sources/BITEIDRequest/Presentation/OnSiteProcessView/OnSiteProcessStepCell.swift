import BITTheming
import SwiftUI

// MARK: - OnSiteProcessStepCell

struct OnSiteProcessStepCell: View {

  // MARK: Lifecycle

  init(icon: Image, iconColor: Color, iconBackground: Color, title: String, detail: String? = nil, isLast: Bool = false) {
    self.icon = icon
    self.iconColor = iconColor
    self.iconBackground = iconBackground
    self.title = title
    self.detail = detail
    self.isLast = isLast
  }

  // MARK: Internal

  var body: some View {
    HStack(alignment: .top, spacing: .x4) {
      VStack(spacing: .x1) {
        icon
          .resizable()
          .renderingMode(.template)
          .scaledToFit()
          .frame(width: glyphSize, height: glyphSize)
          .foregroundStyle(iconColor)
          .frame(width: iconSize, height: iconSize)
          .background(iconBackground, in: .circle)

        if !isLast {
          Rectangle()
            .fill(ThemingAssets.Label.tertiary.swiftUIColor)
            .frame(width: 1)
            .frame(maxHeight: .infinity)
        }
      }
      .accessibilityHidden(true)

      VStack(alignment: .leading, spacing: .x1) {
        Text(title)
          .font(.custom.body)
          .foregroundStyle(ThemingAssets.Label.primary.swiftUIColor)

        if let detail {
          Text(detail)
            .font(.custom.footnote)
            .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
        }
      }
      .frame(minHeight: iconSize)
      .padding(.bottom, isLast ? 0 : .x4)
    }
    .padding(.top, .x1)
    .fixedSize(horizontal: false, vertical: true)
    .accessibilityElement(children: .combine)
  }

  // MARK: Private

  @ScaledMetric(relativeTo: .body) private var iconSize = CGFloat.x8
  @ScaledMetric(relativeTo: .body) private var glyphSize = CGFloat.x4

  private let icon: Image
  private let iconColor: Color
  private let iconBackground: Color
  private let title: String
  private let detail: String?
  private let isLast: Bool

}
