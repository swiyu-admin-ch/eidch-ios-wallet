import BITTheming
import SwiftUI

// MARK: - ScanInstructionsView

struct ScanInstructionsView: View {

  // MARK: Lifecycle

  init(_ instructions: [String]) {
    self.instructions = instructions
  }

  // MARK: Internal

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      ForEach(instructions, id: \.self) { item in
        HStack(alignment: .firstTextBaseline, spacing: .x2) {
          Text("•")
            .accessibilityHidden(true)
          Text(item)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, .x2)
      }
    }
    .font(.custom.body)
    .foregroundStyle(ThemingAssets.Label.secondary.swiftUIColor)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  // MARK: Private

  private let instructions: [String]

}
