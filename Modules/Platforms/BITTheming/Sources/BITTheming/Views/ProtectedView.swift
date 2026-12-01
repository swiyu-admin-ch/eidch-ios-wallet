import SwiftUI
import UIKit

// MARK: - ProtectedView

public struct ProtectedView<Content: View>: View {

  // MARK: Lifecycle

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  // MARK: Public

  public var body: some View {
    ProtectedContentView(content: content)
  }

  // MARK: Private

  private let content: Content
}

// MARK: - ProtectedContentView

private struct ProtectedContentView<Content: View>: UIViewControllerRepresentable {

  let content: Content

  func makeUIViewController(context: Context) -> ProtectedContentViewController {
    ProtectedContentViewController(content: AnyView(content.environment(\.self, context.environment)))
  }

  func updateUIViewController(_ uiViewController: ProtectedContentViewController, context: Context) {
    uiViewController.hostingController.rootView = AnyView(content.environment(\.self, context.environment))
    uiViewController.view.invalidateIntrinsicContentSize()
  }

  func sizeThatFits(_ proposal: ProposedViewSize, uiViewController: ProtectedContentViewController, context: Context) -> CGSize? {
    uiViewController.hostingController.sizeThatFits(in: CGSize(
      width: proposal.width ?? UIView.layoutFittingExpandedSize.width,
      height: proposal.height ?? UIView.layoutFittingExpandedSize.height))
  }
}

// MARK: - ProtectedContentViewController

private class ProtectedContentViewController: UIViewController {

  // MARK: Lifecycle

  init(content: AnyView) {
    hostingController = UIHostingController(rootView: content)
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  // MARK: Internal

  let hostingController: UIHostingController<AnyView>

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .clear
    textField.isSecureTextEntry = true

    guard let secureContainer = textField.subviews.first(where: { NSStringFromClass(type(of: $0)) == "_UITextLayoutCanvasView" }) else { return }

    secureContainer.isUserInteractionEnabled = true
    secureContainer.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(secureContainer)

    addChild(hostingController)
    hostingController.safeAreaRegions = []
    hostingController.view.backgroundColor = .clear
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    secureContainer.addSubview(hostingController.view)
    hostingController.didMove(toParent: self)

    NSLayoutConstraint.activate([
      secureContainer.topAnchor.constraint(equalTo: view.topAnchor),
      secureContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      secureContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      secureContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      hostingController.view.topAnchor.constraint(equalTo: secureContainer.topAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: secureContainer.bottomAnchor),
      hostingController.view.leadingAnchor.constraint(equalTo: secureContainer.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: secureContainer.trailingAnchor),
    ])
  }

  // MARK: Private

  private let textField = UITextField()
}
