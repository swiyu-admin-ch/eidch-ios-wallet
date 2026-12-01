import BITCore
import BITL10n
import BITTheming
import FactoryKit
import SwiftUI

// MARK: - LoginView

struct LoginView: View {

  // MARK: Lifecycle

  init(router: LoginRouter) {
    _viewModel = State(initialValue: Container.shared.loginViewModel(router))
  }

  // MARK: Internal

  var body: some View {
    content()
      .foregroundStyle(ThemingAssets.Grays.white.swiftUIColor)
      .background(
        ThemingAssets.Gradient.gradient4.swiftUIImage
          .resizable()
          .ignoresSafeArea()
          .accessibilityHidden(true))
      .task {
        UIAccessibility.post(notification: .screenChanged, argument: L10n.tkLoginPasswordAlt)
      }
      .accessibilityElement(children: .contain)
      .accessibilityIdentifier(AccessibilityIdentifier.content.rawValue)
  }

  // MARK: Private

  private enum AccessibilityIdentifier: String {
    case content = "loginContent"
    case loginButton
    case pinField
  }

  @Environment(\.sizeCategory) private var sizeCategory
  @Environment(\.verticalSizeClass) private var verticalSizeClass
  @FocusState private var inputFocused: Bool
  @State private var viewModel: LoginViewModel

  @Orientation private var orientation

  private func content() -> some View {
    VStack {
      switch viewModel.state {
      case .loginBiometrics:
        loginBiometricsView()
          .task {
            viewModel.biometricViewDidAppear()
          }
      case .loginPassword:
        loginPasswordView()
      case .locked:
        lockedView()
      case .authenticated:
        loadingView()
      case .cancelled: // only used in confirm flow
        EmptyView()
      }
    }
  }
}

// MARK: - Loading

extension LoginView {
  private func loadingView() -> some View {
    VStack {
      Spacer()
      ProgressView()
        .controlSize(.large)
        .tint(ThemingAssets.Grays.white.swiftUIColor)
      Spacer()
    }
    .frame(maxWidth: .infinity)
  }
}

// MARK: - Locked

extension LoginView {
  private func lockedView() -> some View {
    VStack {
      Spacer()
      VStack(spacing: .x2) {
        Spacer()
        Assets.lock.swiftUIImage
          .accessibilityHidden(true)
        Text(L10n.tkLoginLockedTitle)
          .font(.custom.title)
          .accessibilitySortPriority(1000)
          .multilineTextAlignment(.center)
        if let timeLeft = viewModel.timeLeft {
          Text(timeLeft)
            .multilineTextAlignment(.center)
            .accessibilitySortPriority(900)
        }
        Spacer()
      }
      .frame(maxWidth: .infinity)
      .padding([.horizontal, .bottom], .x4)
      .padding(.top, .x2)
      .accessibilityElement(children: .combine)

      Spacer()

      Group {
        if orientation.isLandscape {
          HStack(spacing: .x2) {
            Spacer()
            lockedViewFooter()
            Spacer()
          }
        } else {
          lockedViewFooter()
            .padding(.bottom, .x4)
        }
      }
      .padding(.horizontal, .x3)
      .padding(.bottom, .x1)
    }
  }

  private func lockedViewFooter() -> some View {
    VStack(spacing: .x4) {
      if viewModel.isBiometricAuthenticationAvailable {
        biometricButton()
          .buttonStyle(.primary)
          .accessibilitySortPriority(800)
          .controlSize(.large)
      }

      Button {
        viewModel.openHelp()
      } label: {
        Text(L10n.tkLoginLockedSecondarybuttonText)
          .frame(maxWidth: .infinity)
      }
      .buttonStyle(.secondary)
      .environment(\.colorScheme, .light)
      .controlSize(.large)
      .accessibilitySortPriority(700)
    }
    .padding(.horizontal, .x6)
  }
}

// MARK: - Login Biometrics

extension LoginView {
  private func loginBiometricsView() -> some View {
    VStack {
      Spacer()
      VStack {
        Assets.login.swiftUIImage
          .accessibilityHidden(true)
        Text(L10n.tkGlobalWelcomeback)
          .font(.custom.title)
        Text(L10n.tkLoginVariantBody)
      }
      .accessibilityElement(children: .combine)
      Spacer()
    }
    .multilineTextAlignment(.center)
    .frame(maxWidth: .infinity)
    .padding(.x6)
  }
}

// MARK: - Login Password

extension LoginView {
  private func loginPasswordView() -> some View {
    ScrollView {
      VStack {
        if orientation.isLandscape {
          loginLandscapeLayout()
        } else {
          loginPortraitLayout()
        }
      }
      .frame(maxWidth: .infinity)
      .multilineTextAlignment(.center)
      .padding(.horizontal, .x6)
      .padding(.vertical, .x2)
    }
    .safeAreaInset(edge: .bottom) {
      if !orientation.isLandscape {
        loginFooterView()
      }
    }
  }

  private func loginLandscapeLayout() -> some View {
    VStack(alignment: .leading) {
      HStack(spacing: .x6) {
        secureField()

        VStack(spacing: .x4) {
          loginButton()
            .accessibilitySortPriority(500)

          if viewModel.isBiometricAuthenticationAvailable {
            biometricButton()
              .buttonStyle(.secondary)
              .accessibilitySortPriority(400)
          }
        }
      }

      attemptsMessageView()
        .padding(.horizontal, .x3)
    }
  }

  @ViewBuilder
  private func loginPortraitLayout() -> some View {
    if verticalSizeClass != .compact {
      VStack {
        if !sizeCategory.isAccessibilityCategory {
          Assets.login.swiftUIImage
            .accessibilityHidden(true)
        }
        Text(L10n.tkGlobalWelcomeback)
          .font(.custom.title)
        Text(L10n.tkLoginFacenotrecognised2Body)
      }
      .accessibilityElement(children: .combine)
      .accessibilitySortPriority(1000)
    }

    VStack(alignment: .leading) {
      secureField()
      attemptsMessageView()
        .padding(.horizontal, .x3)
    }

    Spacer()
  }

  private func loginFooterView() -> some View {
    VStack(spacing: .x4) {
      loginButton()

      if viewModel.isBiometricAuthenticationAvailable {
        biometricButton()
          .buttonStyle(.secondary)
      }
    }
    .padding(.horizontal, .x6)
    .padding(.vertical, .x4)
  }

  private func secureField() -> some View {
    SecureTextField(
      text: $viewModel.pinCode,
      prompt: L10n.globalPasswordBody,
      textColor: ThemingAssets.Label.primary.light,
      tintColor: ThemingAssets.Label.secondary.light)
    {
      viewModel.pinCodeAuthentication()
    }
    .submitLabel(.done)
    .frame(height: 52)
    .padding(.horizontal, .x3)
    .background(ThemingAssets.Grays.white.swiftUIColor)
    .cornerRadius(10)
    .focused($inputFocused)
    .modifier(ShakeEffect(animatableData: CGFloat(viewModel.attempts)))
    .onAppear {
      inputFocused = false
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
        inputFocused = true
      }
    }
    .onChange(of: viewModel.attemptsLeft) {
      UIAccessibility.post(notification: .announcement, argument: viewModel.inputFieldMessage)
    }
    .accessibilityPriorityFocus()
    .secureTextFieldAccessibilityIdentifier(AccessibilityIdentifier.pinField.rawValue)
    .secureTextFieldContentType(.password)
    .accessibilityLabel(L10n.tkLoginPasswordAlt)
    .accessibilitySortPriority(800)
  }

  @ViewBuilder
  private func attemptsMessageView() -> some View {
    if viewModel.attemptsLeft < viewModel.attemptsLimit {
      Text(viewModel.inputFieldMessage)
        .font(.custom.footnote)
        .multilineTextAlignment(.leading)
        .accessibilitySortPriority(700)
    }
  }
}

// MARK: - General

extension LoginView {
  private func biometricButton() -> some View {
    Button {
      Task {
        await viewModel.promptBiometricAuthentication()
      }
    } label: {
      Label(L10n.tkGlobalLoginfaceidPrimarybutton(viewModel.biometricType.text), systemImage: viewModel.biometricType.icon)
        .frame(maxWidth: .infinity)
    }
    .controlSize(.large)
    .environment(\.colorScheme, .light)
  }

  private func loginButton() -> some View {
    Button {
      viewModel.pinCodeAuthentication()
    } label: {
      Text(L10n.tkGlobalLoginPrimarybutton)
        .frame(maxWidth: .infinity)
    }
    .environment(\.colorScheme, .light)
    .buttonStyle(.primary)
    .controlSize(.large)
    .accessibilityIdentifier(AccessibilityIdentifier.loginButton.rawValue)
  }
}

#if DEBUG
#Preview {
  LoginView(router: LoginRouter())
}
#endif
