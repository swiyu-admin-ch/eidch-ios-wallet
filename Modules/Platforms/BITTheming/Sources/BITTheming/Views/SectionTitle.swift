import SwiftUI

// MARK: - SectionTitle

public struct SectionTitle: View {

  // MARK: Lifecycle

  public init(_ title: String) {
    self.title = title
  }

  // MARK: Public

  public var body: some View {
    Text(title)
      .font(.custom.headline)
      .foregroundStyle(ThemingAssets.Label.sectionHeader.swiftUIColor)
      .accessibilityAddTraits(.isHeader)
      .multilineTextAlignment(.leading)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  // MARK: Private

  private let title: String
}

#if DEBUG
#Preview {
  List {
    Section {
      Text("Content")
    } header: {
      SectionTitle("Section title")
    }
  }
}
#endif
