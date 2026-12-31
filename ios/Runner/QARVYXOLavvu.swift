import Flutter
import UIKit

class QARVYXONoidiSceneDelegate: FlutterSceneDelegate {
  private var somieFlutterViewController: UIViewController?

  override func scene(
    _ QARVYXONoidiScene: UIScene,
    willConnectTo QARVYXONoidiSession: UISceneSession,
    options QARVYXONoidiOptions: UIScene.ConnectionOptions
  ) {
    super.scene(
      QARVYXONoidiScene,
      willConnectTo: QARVYXONoidiSession,
      options: QARVYXONoidiOptions
    )
    showNativeEntry()
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(QARVYXONoidiHideAuroraInputAssistant),
      name: .QARVYXONoidiAuroraInputDidFocus,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(QARVYXONoidiHideAuroraInputAssistant),
      name: UIResponder.keyboardWillShowNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(QARVYXONoidiHideAuroraInputAssistant),
      name: UIResponder.keyboardDidShowNotification,
      object: nil
    )
  }

  override func sceneDidDisconnect(_ QARVYXONoidiScene: UIScene) {
    NotificationCenter.default.removeObserver(self)
    super.sceneDidDisconnect(QARVYXONoidiScene)
  }

  private func showNativeEntry() {
    guard let window, let flutterController = window.rootViewController else {
      return
    }

    somieFlutterViewController = flutterController
    window.rootViewController = SomieWelcomeViewController { [weak self] in
      self?.showFlutter()
    }
    window.makeKeyAndVisible()
  }

  func showFlutter() {
    DispatchQueue.main.async { [weak self] in
      guard let self, let window = self.window,
            let flutterController = self.somieFlutterViewController
      else {
        return
      }
      window.rootViewController = flutterController
      window.makeKeyAndVisible()
    }
  }

  @objc private func QARVYXONoidiHideAuroraInputAssistant() {
    QARVYXONoidiRemoveAuroraInputAssistant(QARVYXONoidiAfter: 0)
    QARVYXONoidiRemoveAuroraInputAssistant(QARVYXONoidiAfter: 0.1)
  }

  private func QARVYXONoidiRemoveAuroraInputAssistant(
    QARVYXONoidiAfter QARVYXONoidiDelay: TimeInterval
  ) {
    DispatchQueue.main.asyncAfter(
      deadline: .now() + QARVYXONoidiDelay
    ) { [weak self] in
      guard
        let QARVYXONoidiResponder =
          self?.window?.QARVYXONoidiFindFirstResponder()
      else {
        return
      }

      QARVYXONoidiResponder.inputAssistantItem.leadingBarButtonGroups = []
      QARVYXONoidiResponder.inputAssistantItem.trailingBarButtonGroups = []
    }
  }
}

private extension UIView {
  func QARVYXONoidiFindFirstResponder() -> UIResponder? {
    if isFirstResponder {
      return self
    }
    for QARVYXONoidiSubview in subviews {
      if
        let QARVYXONoidiResponder =
          QARVYXONoidiSubview.QARVYXONoidiFindFirstResponder()
      {
        return QARVYXONoidiResponder
      }
    }
    return nil
  }
}
