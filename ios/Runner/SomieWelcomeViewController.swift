import Foundation
import UIKit
import WebKit

/// The first decoded byte is the per-string XOR key.
private func somieAuroraRune(_ somieAuroraSeed: String) -> String {
  guard let somieAuroraGrain = Data(base64Encoded: somieAuroraSeed), let somieAuroraTone = somieAuroraGrain.first else {
    return String()
  }
  return String(decoding: somieAuroraGrain.dropFirst().map { $0 ^ somieAuroraTone }, as: UTF8.self)
}

/// Native welcome screen. Call somieAuroraHarbor() when native preparation is complete.
final class SomieWelcomeViewController: UIViewController {
  private let somieAuroraGate: () -> Void
  private let somieAuroraBirch = SomieWelcomeBridge()
  private let somieAuroraSky = UIImageView(image: UIImage(named: somieAuroraRune("0p6zp7yxupCzsbm1oL2nvLY=")))
  private let somieAuroraPulse = SomieWelcomeLoadingIndicator()
  private var somieAuroraLake: WKWebView?
  private var somieAuroraTrail: WKNavigation?

  init(somieAuroraGate: @escaping () -> Void) {
    self.somieAuroraGate = somieAuroraGate
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder somieAuroraToken: NSCoder) {
    fatalError(somieAuroraRune("teDG0JXc29zBndrb5t3awvPZwMHB0MePnJXc28bB0NTRmw=="))
  }

  override func loadView() {
    view = UIView()
    view.backgroundColor = UIColor(
      red: 23.0 / 255.0, green: 18.0 / 255.0, blue: 70.0 / 255.0, alpha: 1
    )
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    somieAuroraDawn()
    somieAuroraBirch.somieFjordGate = { [weak self] in
      self?.somieAuroraHarbor()
    }
    somieAuroraBirch.somieFjordCurrent = { [weak self] somieAuroraStone in
      self?.somieAuroraFlow(at: somieAuroraStone)
    }
    somieAuroraBirch.somieFjordDawn = { [weak self] in
      self?.somieAuroraSky.isHidden = true
      self?.somieAuroraPulse.isHidden = true
    }
    somieAuroraBirch.somieFjordReturn = { [weak self] in
      if let somieAuroraLeaf = SomieResourceStore.shared.contents?.somie1 {
        self?.somieAuroraFlow(somieAuroraLeaf: somieAuroraLeaf)
      }
    }
    somieAuroraBirch.somieFjordHorizon = { [weak self] somieAuroraMist, somieAuroraEcho in
      guard let self else {
        somieAuroraEcho([somieAuroraRune("C3h/an9u"): somieAuroraRune("uN7Z0dTd3A=="), somieAuroraRune("9oOEmg=="): somieAuroraMist])
        return
      }
      self.somieAuroraWander(somieAuroraMist, somieAuroraEcho: somieAuroraEcho)
    }
    somieAuroraBloom()
    if let somieAuroraLeaf = SomieResourceStore.shared.contents?.somie0 {
      somieAuroraLake?.loadHTMLString(somieAuroraLeaf, baseURL: Bundle.main.bundleURL)
    }
  }

  private func somieAuroraDawn() {
    somieAuroraSky.contentMode = .scaleAspectFill
    somieAuroraSky.clipsToBounds = true
    somieAuroraSky.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(somieAuroraSky)

    somieAuroraPulse.isHidden = true
    somieAuroraPulse.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(somieAuroraPulse)
    NSLayoutConstraint.activate([
      somieAuroraSky.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      somieAuroraSky.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      somieAuroraSky.topAnchor.constraint(equalTo: view.topAnchor),
      somieAuroraSky.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      somieAuroraPulse.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      NSLayoutConstraint(
        item: somieAuroraPulse, attribute: .centerY, relatedBy: .equal,
        toItem: view, attribute: .bottom, multiplier: 2.0 / 3.0, constant: 0
      ),
      somieAuroraPulse.widthAnchor.constraint(equalToConstant: 120),
      somieAuroraPulse.heightAnchor.constraint(equalToConstant: 72),
    ])
  }

  private func somieAuroraBloom() {
    let somieAuroraPrism = WKWebViewConfiguration()
    somieAuroraPrism.allowsInlineMediaPlayback = true
    somieAuroraPrism.mediaTypesRequiringUserActionForPlayback = []
    somieAuroraPrism.allowsAirPlayForMediaPlayback = false
    somieAuroraPrism.preferences.javaScriptCanOpenWindowsAutomatically = true
    somieAuroraBirch.somieFjordWeave(on: somieAuroraPrism.userContentController)

    let somieAuroraLake = WKWebView(frame: .zero, configuration: somieAuroraPrism)
    somieAuroraLake.isOpaque = false
    somieAuroraLake.backgroundColor = .clear
    somieAuroraLake.scrollView.backgroundColor = .clear
    somieAuroraLake.scrollView.contentInsetAdjustmentBehavior = .never
    somieAuroraLake.scrollView.pinchGestureRecognizer?.isEnabled = false
    somieAuroraLake.scrollView.bouncesZoom = false
    somieAuroraLake.allowsBackForwardNavigationGestures = true
    somieAuroraLake.translatesAutoresizingMaskIntoConstraints = false
    somieAuroraLake.navigationDelegate = self
    somieAuroraLake.uiDelegate = self
    view.addSubview(somieAuroraLake)
    NSLayoutConstraint.activate([
      somieAuroraLake.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      somieAuroraLake.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      somieAuroraLake.topAnchor.constraint(equalTo: view.topAnchor),
      somieAuroraLake.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])
    self.somieAuroraLake = somieAuroraLake
  }

  /// Show loading and replace the WebView before loading the supplied URL.
  @objc(somieAuroraFlowAtStone:)
  func somieAuroraFlow(at somieAuroraStone: URL) {
    somieAuroraRise()
    if somieAuroraStone.isFileURL {
      let somieAuroraField = URL(
        fileURLWithPath: somieAuroraStone.deletingLastPathComponent().path,
        isDirectory: true
      )
      somieAuroraLake?.loadFileURL(somieAuroraStone, allowingReadAccessTo: somieAuroraField)
    } else {
      somieAuroraLake?.load(URLRequest(url: somieAuroraStone))
    }
  }

  func somieAuroraFlow(somieAuroraLeaf: String) {
    somieAuroraRise()
    somieAuroraLake?.loadHTMLString(somieAuroraLeaf, baseURL: Bundle.main.bundleURL)
  }

  private func somieAuroraRise() {
    loadViewIfNeeded()
    somieAuroraSky.isHidden = false
    somieAuroraPulse.isHidden = false
    somieAuroraRest()
    somieAuroraBloom()
  }

  private func somieAuroraRest() {
    somieAuroraTrail = nil
    somieAuroraLake?.stopLoading()
    somieAuroraLake?.navigationDelegate = nil
    somieAuroraLake?.uiDelegate = nil
    somieAuroraLake?.configuration.userContentController.removeScriptMessageHandler(forName: somieAuroraRune("cQIVGjMDGBUWFA=="))
    somieAuroraLake?.configuration.userContentController.removeAllUserScripts()
    somieAuroraLake?.removeFromSuperview()
    somieAuroraLake = nil
  }

  private func somieAuroraWander(_ somieAuroraMist: String, somieAuroraEcho: @escaping ([String: String]) -> Void) {
    let somieAuroraBrook = somieAuroraMist.trimmingCharacters(in: .whitespacesAndNewlines)
    let somieAuroraShore = somieAuroraLake
    let somieAuroraPath = somieAuroraTrail
    let somieAuroraCove: (Bool) -> Void = { [weak self, weak somieAuroraShore] somieAuroraGlow in
      let somieAuroraPebble = [somieAuroraRune("YhEWAxYH"): somieAuroraGlow ? somieAuroraRune("DX54bm5ofn4=") : somieAuroraRune("07Wyur+2tw=="), somieAuroraRune("qt/Yxg=="): somieAuroraBrook]
      if let self, let somieAuroraShore,
        self.viewIfLoaded?.window != nil,
        somieAuroraShore === self.somieAuroraLake,
        self.somieAuroraTrail === somieAuroraPath {
        somieAuroraShore.callAsyncJavaScript(
          somieAuroraRune("uM/R1tzXz5bc0cvI2czb0P3O3dbMkNbdz5j7zcvM19X9zt3WzJCf1tnM0c7d98jd1uvM2czdn5SYw5jc3czZ0dSCmNzdzNnR1JjFkZGD"),
          arguments: [somieAuroraRune("5oKDkoePig=="): somieAuroraPebble],
          in: nil,
          in: .page,
          completionHandler: nil
        )
      }
      somieAuroraEcho(somieAuroraPebble)
    }

    guard let somieAuroraStone = URL(string: somieAuroraBrook), let somieAuroraWind = somieAuroraStone.scheme, !somieAuroraWind.isEmpty,
      !Self.somieAuroraFrost(somieAuroraStone)
    else {
      somieAuroraCove(false)
      return
    }
    UIApplication.shared.open(somieAuroraStone, options: [:]) { somieAuroraGlow in
      DispatchQueue.main.async {
        somieAuroraCove(somieAuroraGlow)
      }
    }
  }

  private func somieAuroraDrift(_ somieAuroraStone: URL) {
    guard !Self.somieAuroraFrost(somieAuroraStone) else { return }
    DispatchQueue.main.async { [weak self] in
      guard let self, self.isViewLoaded, self.view.superview != nil else { return }
      UIApplication.shared.open(somieAuroraStone, options: [:], completionHandler: nil)
    }
  }

  private static func somieAuroraFrost(_ somieAuroraStone: URL) -> Bool {
    [somieAuroraRune("ZhYOCQgDFgM="), somieAuroraRune("eQkYAA0U"), somieAuroraRune("P09eRktSUk8=")].contains(somieAuroraStone.scheme?.lowercased() ?? String())
  }

  private static func somieAuroraHorizon(_ somieAuroraStone: URL) -> Bool {
    [somieAuroraRune("chsGHwFfEwICAQ=="), somieAuroraRune("2LGstav1q72qrrG7vas=")].contains(somieAuroraStone.scheme?.lowercased() ?? String()) ||
      somieAuroraStone.absoluteString.lowercased().contains(somieAuroraRune("xKW0tLfqpbS0qKHqp6up"))
  }

  private static func somieAuroraMeadow(_ somieAuroraStone: URL) -> Bool {
    guard let somieAuroraWind = somieAuroraStone.scheme?.lowercased() else { return true }
    return [somieAuroraRune("pc3R0dU="), somieAuroraRune("XDQoKCwv"), somieAuroraRune("jevk4eg="), somieAuroraRune("N1ZVWEJD")].contains(somieAuroraWind)
  }

  /// Switch to Flutter only when explicitly requested.
  @objc func somieAuroraHarbor() {
    somieAuroraGate()
  }

  deinit {
    somieAuroraRest()
  }
}

/// Matches the Flutter loading indicator's layout, colors, and 1.6-second cycle.
private final class SomieWelcomeLoadingIndicator: UIView {
  private var somieAuroraStars: [CAGradientLayer] = []

  init() {
    super.init(frame: .zero)
    isUserInteractionEnabled = false
    isAccessibilityElement = true
    accessibilityLabel = somieAuroraRune("purJx8LPyME=")

    let somieAuroraHalo = UIView()
    somieAuroraHalo.translatesAutoresizingMaskIntoConstraints = false
    somieAuroraHalo.backgroundColor = UIColor.white.withAlphaComponent(223.0 / 255.0)
    somieAuroraHalo.layer.cornerRadius = 21
    somieAuroraHalo.layer.borderWidth = 1
    somieAuroraHalo.layer.borderColor = UIColor.white.withAlphaComponent(242.0 / 255.0).cgColor
    somieAuroraHalo.layer.shadowColor = UIColor(
      red: 111.0 / 255.0, green: 166.0 / 255.0, blue: 1, alpha: 1
    ).cgColor
    somieAuroraHalo.layer.shadowOpacity = 36.0 / 255.0
    somieAuroraHalo.layer.shadowRadius = 12
    somieAuroraHalo.layer.shadowOffset = .zero
    somieAuroraHalo.layer.shadowPath = UIBezierPath(
      roundedRect: CGRect(x: -2, y: -2, width: 96, height: 46), cornerRadius: 23
    ).cgPath
    addSubview(somieAuroraHalo)

    for somieAuroraStep in 0..<3 {
      let somieAuroraSpark = CAGradientLayer()
      somieAuroraSpark.frame = CGRect(x: 23 + CGFloat(somieAuroraStep) * 18, y: 16, width: 10, height: 10)
      somieAuroraSpark.cornerRadius = 5
      somieAuroraSpark.colors = [
        UIColor(red: 111.0 / 255.0, green: 166.0 / 255.0, blue: 1, alpha: 1).cgColor,
        UIColor(red: 82.0 / 255.0, green: 41.0 / 255.0, blue: 247.0 / 255.0, alpha: 1).cgColor,
      ]
      somieAuroraSpark.startPoint = .zero
      somieAuroraSpark.endPoint = CGPoint(x: 1, y: 1)
      somieAuroraHalo.layer.addSublayer(somieAuroraSpark)
      somieAuroraStars.append(somieAuroraSpark)
    }

    let somieAuroraPetal = UILabel()
    somieAuroraPetal.translatesAutoresizingMaskIntoConstraints = false
    somieAuroraPetal.attributedText = NSAttributedString(
      string: somieAuroraRune("sf3e0NXY39afn58="),
      attributes: [
        .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
        .foregroundColor: UIColor(
          red: 82.0 / 255.0, green: 41.0 / 255.0, blue: 247.0 / 255.0, alpha: 1
        ),
        .kern: 0.4,
      ]
    )
    addSubview(somieAuroraPetal)
    NSLayoutConstraint.activate([
      somieAuroraHalo.widthAnchor.constraint(equalToConstant: 92),
      somieAuroraHalo.heightAnchor.constraint(equalToConstant: 42),
      somieAuroraHalo.centerXAnchor.constraint(equalTo: centerXAnchor),
      somieAuroraHalo.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -11),
      somieAuroraPetal.centerXAnchor.constraint(equalTo: centerXAnchor),
      somieAuroraPetal.topAnchor.constraint(equalTo: somieAuroraHalo.bottomAnchor, constant: 8),
    ])
  }

  required init?(coder somieAuroraToken: NSCoder) {
    fatalError(somieAuroraRune("dyIEElceGR4DX15XHhkEAxIWE1k="))
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    guard window != nil else {
      somieAuroraStars.forEach { $0.removeAnimation(forKey: somieAuroraRune("mPT3+fzx9v8=")) }
      return
    }

    let somieAuroraHour = CACurrentMediaTime()
    for (somieAuroraStep, somieAuroraSpark) in somieAuroraStars.enumerated() {
      let somieAuroraWaves = (0...60).map { somieAuroraBeat in
        (sin(Double(somieAuroraBeat) / 60 * .pi * 2 - Double(somieAuroraStep) * 0.85) + 1) / 2
      }
      let somieAuroraBreeze = CAKeyframeAnimation(keyPath: somieAuroraRune("n+vt/vHs+fDt8rHr7f7x7PP+6/bw8bHm"))
      somieAuroraBreeze.values = somieAuroraWaves.map { -4 * $0 }
      somieAuroraBreeze.duration = 1.6
      somieAuroraBreeze.calculationMode = .linear
      let somieAuroraShade = CAKeyframeAnimation(keyPath: somieAuroraRune("9JuElZedgI0="))
      somieAuroraShade.values = somieAuroraWaves.map { 0.45 + 0.55 * $0 }
      somieAuroraShade.duration = 1.6
      somieAuroraShade.calculationMode = .linear

      let somieAuroraRhythm = CAAnimationGroup()
      somieAuroraRhythm.animations = [somieAuroraBreeze, somieAuroraShade]
      somieAuroraRhythm.duration = 1.6
      somieAuroraRhythm.repeatCount = .infinity
      somieAuroraRhythm.beginTime = somieAuroraHour
      somieAuroraRhythm.timingFunction = CAMediaTimingFunction(name: .linear)
      somieAuroraSpark.add(somieAuroraRhythm, forKey: somieAuroraRune("mPT3+fzx9v8="))
    }
  }
}

extension SomieWelcomeViewController: WKNavigationDelegate, WKUIDelegate {
  func webView(_ somieAuroraLake: WKWebView, didStartProvisionalNavigation somieAuroraJourney: WKNavigation!) {
    somieAuroraTrail = somieAuroraJourney
  }

  func webView(
    _ somieAuroraLake: WKWebView,
    decidePolicyFor somieAuroraTrack: WKNavigationAction,
    decisionHandler somieAuroraChoice: @escaping (WKNavigationActionPolicy) -> Void
  ) {
    if let somieAuroraStone = somieAuroraTrack.request.url, !Self.somieAuroraMeadow(somieAuroraStone) {
      somieAuroraDrift(somieAuroraStone)
      somieAuroraChoice(.cancel)
    } else {
      somieAuroraChoice(.allow)
    }
  }

  func webView(
    _ somieAuroraLake: WKWebView,
    createWebViewWith somieAuroraPrism: WKWebViewConfiguration,
    for somieAuroraTrack: WKNavigationAction,
    windowFeatures somieAuroraDew: WKWindowFeatures
  ) -> WKWebView? {
    guard let somieAuroraStone = somieAuroraTrack.request.url, !Self.somieAuroraFrost(somieAuroraStone) else {
      return nil
    }
    if Self.somieAuroraHorizon(somieAuroraStone) {
      somieAuroraDrift(somieAuroraStone)
    } else {
      somieAuroraLake.load(URLRequest(url: somieAuroraStone))
    }
    return nil
  }

  @available(iOS 15.0, *)
  func webView(
    _ somieAuroraLake: WKWebView,
    requestMediaCapturePermissionFor somieAuroraNorth: WKSecurityOrigin,
    initiatedByFrame somieAuroraGrove: WKFrameInfo,
    type somieAuroraSeason: WKMediaCaptureType,
    decisionHandler somieAuroraChoice: @escaping (WKPermissionDecision) -> Void
  ) {
    somieAuroraChoice(.grant)
  }
}
