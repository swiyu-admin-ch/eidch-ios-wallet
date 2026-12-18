import SwiftUI

// MARK: - InformationHero

public struct InformationHero<Content: View>: View {

  // MARK: Lifecycle

  public init(
    background: CardBackground = .informationDefault,
    isDecorative: Bool = true,
    @ViewBuilder content: () -> Content)
  {
    card = Card(background: background, content: content)
    self.isDecorative = isDecorative
  }

  // MARK: Public

  public var body: some View {
    card
      .accessibilityHidden(isDecorative)
      .accessibilityIdentifier(AccessibilityIdentifier.image.rawValue)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case image
  }

  private let card: Card<Content>
  private let isDecorative: Bool
}

extension InformationHero where Content == Image {
  public init(image: Image, background: CardBackground = .informationDefault) {
    card = Card(background: background, image: image)
    isDecorative = true
  }
}

extension InformationHero where Content == LottieView {
  public init(lottie: LottieView, background: CardBackground = .informationDefault) {
    card = Card(background: background, lottieView: lottie)
    isDecorative = true
  }
}

extension CardBackground {
  public static var informationDefault: CardBackground {
    .color(ThemingAssets.Background.secondary.swiftUIColor)
  }
}
