import SwiftUI

// MARK: - SectionView

public struct SectionView<Content: View>: View {

  // MARK: Lifecycle

  public init(title: String? = nil, footer: String? = nil, @ViewBuilder content: () -> Content) {
    self.title = title
    self.footer = footer
    self.content = content()
  }

  // MARK: Public

  public var body: some View {
    Section {
      content
    } header: {
      if let title, !title.isEmpty {
        SectionTitle(title)
      }
    } footer: {
      if let footer, !footer.isEmpty {
        SectionFooter(footer)
      }
    }
  }

  // MARK: Private

  private let title: String?
  private let footer: String?
  private let content: Content

}

#if DEBUG
#Preview {
  SectionView(title: "Section title", footer: "Section footer") {
    Text("Content")
  }
}
#endif
