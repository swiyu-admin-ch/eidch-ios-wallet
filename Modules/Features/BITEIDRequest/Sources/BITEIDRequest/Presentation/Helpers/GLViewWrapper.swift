import SwiftUI
import UIKit

// MARK: - GLViewWrapper

struct GLViewWrapper: UIViewRepresentable {

  // MARK: Lifecycle

  init(
    _ getGLView: @escaping @MainActor (Int, Int) -> UIView,
    orientation: UIDeviceOrientation = .portrait,
    viewDidLoad: (@MainActor () -> Void)? = nil)
  {
    self.getGLView = getGLView
    self.orientation = orientation
    self.viewDidLoad = viewDidLoad
  }

  // MARK: Internal

  let getGLView: @MainActor (Int, Int) -> UIView
  let viewDidLoad: (@MainActor () -> Void)?

  func makeUIView(context _: Context) -> ContainerView {
    ContainerView(getGLView: getGLView, orientation: orientation, viewDidLoad: viewDidLoad)
  }

  func updateUIView(_ uiView: ContainerView, context _: Context) {
    uiView.updateGLViewClosure(getGLView)
    uiView.updateOrientation(orientation)
  }

  // MARK: Private

  private let orientation: UIDeviceOrientation
}

// MARK: - ContainerView

final class ContainerView: UIView {

  // MARK: Lifecycle

  init(getGLView: @escaping @MainActor (Int, Int) -> UIView, orientation: UIDeviceOrientation, viewDidLoad: (@MainActor () -> Void)?) {
    self.getGLView = getGLView
    self.orientation = orientation
    self.viewDidLoad = viewDidLoad
    super.init(frame: .zero)
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  // MARK: Internal

  override func layoutSubviews() {
    super.layoutSubviews()

    let width = Int(bounds.width)
    let height = Int(bounds.height)

    guard width > 0, height > 0 else { return }

    let shouldReplaceGLView = glViewSize.map { $0.0 != width || $0.1 != height } ?? true

    if glView == nil || shouldReplaceGLView {
      replaceGLView(width: width, height: height)
      glViewSize = (width, height)
    }

    applyOrientationTransform()
  }

  func updateGLViewClosure(_ newClosure: @escaping @MainActor (Int, Int) -> UIView) {
    getGLView = newClosure
  }

  func updateOrientation(_ newOrientation: UIDeviceOrientation) {
    guard orientation != newOrientation else { return }
    orientation = newOrientation
    setNeedsLayout()
  }

  // MARK: Private

  private var getGLView: @MainActor (Int, Int) -> UIView
  private var glView: UIView?
  private var glViewSize: (Int, Int)?
  private var orientation: UIDeviceOrientation
  private var viewDidLoad: (@MainActor () -> Void)?

  private func replaceGLView(width: Int, height: Int) {
    glView?.removeFromSuperview()

    let newGLView = getGLView(width, height)
    newGLView.autoresizingMask = []
    addSubview(newGLView)
    glView = newGLView

    if let viewDidLoad {
      self.viewDidLoad = nil
      DispatchQueue.main.async { viewDidLoad() }
    }
  }

  private func applyOrientationTransform() {
    guard let glView else { return }

    let angle: CGFloat = switch orientation {
    case .landscapeLeft:
      -.pi / 2
    case .landscapeRight:
      .pi / 2
    case .portraitUpsideDown:
      .pi
    default:
      0
    }

    glView.transform = .identity
    glView.bounds = CGRect(origin: .zero, size: bounds.size)

    if angle != 0 {
      glView.bounds = CGRect(origin: .zero, size: CGSize(width: bounds.height, height: bounds.width))
      glView.transform = CGAffineTransform(rotationAngle: angle)
    }

    glView.center = CGPoint(x: bounds.midX, y: bounds.midY)
  }
}
