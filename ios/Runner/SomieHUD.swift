import UIKit

/// Global native feedback styled after the H5 loading card and text toast.
enum SomieHUD {
  private static var loadingView: SomieLoadingOverlay?
  private static var toastView: UIView?
  private static var toastDismissWork: DispatchWorkItem?

  static func showLoading(_ message: String = "Loading...") {
    onMain {
      guard let window = activeWindow() else { return }
      if let loadingView, loadingView.superview === window {
        loadingView.messageLabel.text = message
        window.bringSubviewToFront(loadingView)
        return
      }
      loadingView?.removeFromSuperview()
      let overlay = SomieLoadingOverlay(message: message)
      overlay.frame = window.bounds
      overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      window.addSubview(overlay)
      loadingView = overlay
    }
  }

  static func hideLoading() {
    onMain {
      loadingView?.removeFromSuperview()
      loadingView = nil
    }
  }

  static func showToast(_ message: String, duration: TimeInterval = 2) {
    onMain {
      dismissToast()
      guard let window = activeWindow() else { return }
      let toast = UIView()
      toast.translatesAutoresizingMaskIntoConstraints = false
      toast.isUserInteractionEnabled = false
      toast.backgroundColor = UIColor(white: 17.0 / 255.0, alpha: 0.7)
      toast.layer.cornerRadius = 5

      let label = UILabel()
      label.translatesAutoresizingMaskIntoConstraints = false
      label.text = message
      label.font = .systemFont(ofSize: 13)
      label.textColor = .white
      label.textAlignment = .center
      label.numberOfLines = 0
      toast.addSubview(label)
      window.addSubview(toast)
      NSLayoutConstraint.activate([
        toast.centerXAnchor.constraint(equalTo: window.centerXAnchor),
        toast.centerYAnchor.constraint(equalTo: window.centerYAnchor),
        toast.widthAnchor.constraint(lessThanOrEqualTo: window.widthAnchor, multiplier: 0.8),
        label.leadingAnchor.constraint(equalTo: toast.leadingAnchor, constant: 20),
        label.trailingAnchor.constraint(equalTo: toast.trailingAnchor, constant: -20),
        label.topAnchor.constraint(equalTo: toast.topAnchor, constant: 10),
        label.bottomAnchor.constraint(equalTo: toast.bottomAnchor, constant: -10),
      ])
      toastView = toast
      UIAccessibility.post(notification: .announcement, argument: message)

      let work = DispatchWorkItem { [weak toast] in
        guard toast === toastView else { return }
        dismissToast()
      }
      toastDismissWork = work
      DispatchQueue.main.asyncAfter(deadline: .now() + max(0, duration), execute: work)
    }
  }

  static func hideToast() {
    onMain { dismissToast() }
  }

  private static func dismissToast() {
    toastDismissWork?.cancel()
    toastDismissWork = nil
    toastView?.removeFromSuperview()
    toastView = nil
  }

  private static func activeWindow() -> UIWindow? {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
      .flatMap { $0.windows }
    return windows.first(where: { $0.isKeyWindow }) ?? windows.first(where: {
      !$0.isHidden && $0.windowLevel == .normal
    })
  }

  private static func onMain(_ action: @escaping () -> Void) {
    if Thread.isMainThread {
      action()
    } else {
      DispatchQueue.main.async(execute: action)
    }
  }
}

private final class SomieLoadingOverlay: UIView {
  let messageLabel = UILabel()

  init(message: String) {
    super.init(frame: .zero)
    backgroundColor = UIColor(
      red: 28.0 / 255.0, green: 32.0 / 255.0, blue: 58.0 / 255.0, alpha: 0.34
    )
    isUserInteractionEnabled = true
    accessibilityViewIsModal = true

    let card = UIView()
    card.translatesAutoresizingMaskIntoConstraints = false
    card.backgroundColor = .white
    card.layer.cornerRadius = 17
    card.layer.shadowColor = UIColor(
      red: 28.0 / 255.0, green: 32.0 / 255.0, blue: 58.0 / 255.0, alpha: 1
    ).cgColor
    card.layer.shadowOpacity = 0.2
    card.layer.shadowRadius = 15
    card.layer.shadowOffset = CGSize(width: 0, height: 12)
    addSubview(card)

    let spinner = SomieLoadingSpinner()
    spinner.translatesAutoresizingMaskIntoConstraints = false
    card.addSubview(spinner)

    messageLabel.translatesAutoresizingMaskIntoConstraints = false
    messageLabel.text = message
    messageLabel.font = .systemFont(ofSize: 15, weight: .bold)
    messageLabel.textColor = UIColor(
      red: 28.0 / 255.0, green: 32.0 / 255.0, blue: 58.0 / 255.0, alpha: 1
    )
    messageLabel.textAlignment = .center
    messageLabel.numberOfLines = 0
    card.addSubview(messageLabel)

    let width = card.widthAnchor.constraint(equalToConstant: 270)
    width.priority = .defaultHigh
    NSLayoutConstraint.activate([
      card.centerXAnchor.constraint(equalTo: centerXAnchor),
      card.centerYAnchor.constraint(equalTo: centerYAnchor),
      card.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 24),
      card.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -24),
      width,
      spinner.centerXAnchor.constraint(equalTo: card.centerXAnchor),
      spinner.topAnchor.constraint(equalTo: card.topAnchor, constant: 26),
      spinner.widthAnchor.constraint(equalToConstant: 30),
      spinner.heightAnchor.constraint(equalToConstant: 30),
      messageLabel.topAnchor.constraint(equalTo: spinner.bottomAnchor, constant: 13),
      messageLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 21),
      messageLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -21),
      messageLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -26),
    ])
  }

  required init?(coder: NSCoder) {
    fatalError("Use init(message:) instead.")
  }
}

private final class SomieLoadingSpinner: UIView {
  private let track = CAShapeLayer()
  private let arc = CAShapeLayer()

  init() {
    super.init(frame: .zero)
    isUserInteractionEnabled = false
    let blue = UIColor(red: 111.0 / 255.0, green: 166.0 / 255.0, blue: 1, alpha: 1)
    track.strokeColor = blue.withAlphaComponent(0.25).cgColor
    arc.strokeColor = blue.cgColor
    for shape in [track, arc] {
      shape.fillColor = UIColor.clear.cgColor
      shape.lineWidth = 3
      layer.addSublayer(shape)
    }
    arc.strokeEnd = 0.25
  }

  required init?(coder: NSCoder) {
    fatalError("Use init() instead.")
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    let center = CGPoint(x: bounds.midX, y: bounds.midY)
    let radius = max(0, min(bounds.width, bounds.height) / 2 - 1.5)
    let path = UIBezierPath(
      arcCenter: center, radius: radius,
      startAngle: -.pi * 0.75, endAngle: .pi * 1.25, clockwise: true
    ).cgPath
    for shape in [track, arc] {
      shape.frame = bounds
      shape.path = path
    }
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    guard window != nil else {
      arc.removeAnimation(forKey: "spin")
      return
    }
    let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
    rotation.fromValue = 0
    rotation.toValue = Double.pi * 2
    rotation.duration = 0.8
    rotation.repeatCount = .infinity
    rotation.timingFunction = CAMediaTimingFunction(name: .linear)
    arc.add(rotation, forKey: "spin")
  }
}
