import SwiftUI

public enum ToastPosition {
  case top
  case bottom

  // MARK: Internal

  var edge: Edge {
    switch self {
    case .top: .top
    case .bottom: .bottom
    }
  }

  var alignment: Alignment {
    switch self {
    case .top: .top
    case .bottom: .bottom
    }
  }

  var edgeSet: Edge.Set {
    switch self {
    case .top: Edge.Set.top
    case .bottom: Edge.Set.bottom
    }
  }
}
