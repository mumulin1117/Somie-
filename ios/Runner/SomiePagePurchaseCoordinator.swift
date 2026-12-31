import Foundation

/// The first decoded byte is the per-string XOR key.
private func somieTundraRune(_ somieTundraSeed: String) -> String {
  guard let somieTundraGrain = Data(base64Encoded: somieTundraSeed), let somieTundraTone = somieTundraGrain.first else {
    return String()
  }
  return String(decoding: somieTundraGrain.dropFirst().map { $0 ^ somieTundraTone }, as: UTF8.self)
}

extension Notification.Name {
  static let somieTundraSignal = Notification.Name(somieTundraRune("XwwwMjY6Dz4mDTouKjosKzo7"))
}

/// Carries the H5 purchase through NotificationCenter without calling StoreKit.
final class SomiePagePayRequest {
  let somieTundraPebble: Any?
  private var somieTundraEcho: ((Bool) -> Void)?

  init(somieTundraPebble: Any?, somieTundraEcho: @escaping (Bool) -> Void) {
    self.somieTundraPebble = somieTundraPebble
    self.somieTundraEcho = somieTundraEcho
  }

  func somieTundraSettle(_ somieTundraGlow: Bool) {
    let somieTundraChime = somieTundraEcho
    somieTundraEcho = nil
    somieTundraChime?(somieTundraGlow)
  }
}

/// Observes page purchases and coordinates the existing purchase library and SDK verification.
final class SomiePagePurchaseCoordinator: NSObject {
  private var somieTundraLantern: SomiePagePayRequest?
  private let somieTundraRiver = URLSession(
    configuration: .ephemeral,
    delegate: SomieReceiptSessionDelegate(),
    delegateQueue: nil
  )

  override init() {
    super.init()
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(somieTundraListen(_:)),
      name: .somieTundraSignal,
      object: nil
    )
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
    somieTundraRiver.invalidateAndCancel()
  }

  @objc private func somieTundraListen(_ somieTundraBreeze: Notification) {
    guard let somieTundraParcel = somieTundraBreeze.object as? SomiePagePayRequest else { return }
    guard let somieTundraPebble = somieTundraParcel.somieTundraPebble as? [String: Any],
      let somieTundraBirch = somieTundraPebble[somieTundraRune("lP3w")] as? String,
      !somieTundraBirch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
      let somieTundraCedar = somieTundraPebble[somieTundraRune("aQoGDQw=")] as? String,
      !somieTundraCedar.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    else {
      SomieHUD.showToast(somieTundraRune("66KFnYqHgo/Lm56ZiIOKmI7LgoWNhJmGip+ChIXF"))
      somieTundraParcel.somieTundraSettle(false)
      return
    }

    somieTundraLantern = somieTundraParcel
    SomieHUD.showLoading(somieTundraRune("y5u5pKiuuLiipazru765qKOquK7l5eU="))
    guard let somieTundraMist = somieTundraPebble[somieTundraRune("bBoJHgUKBQ8NGAUDAg==")],
      let somieTundraMap = SomieReceiptConfiguration(somieTundraMist)
    else {
      somieTundraSettle(somieTundraParcel, somieTundraGlow: false, somieTundraNote: somieTundraRune("cCAFAhMYEQMVUAYVAhkWGRMRBBkfHlAZA1AFHhEGERkcERIcFV4="))
      return
    }
    somieTundraBloom(somieTundraBirch: somieTundraBirch, somieTundraCedar: somieTundraCedar, somieTundraMap: somieTundraMap, somieTundraParcel: somieTundraParcel)
  }

  private func somieTundraBloom(
    somieTundraBirch: String,
    somieTundraCedar: String,
    somieTundraMap: SomieReceiptConfiguration,
    somieTundraParcel: SomiePagePayRequest
  ) {
    let somieTundraCompass = SomiePurchaseManager.shared
    somieTundraCompass.onFailure = { [weak self] somieTundraRain in
      somieTundraCompass.onFailure = nil
      somieTundraCompass.onSuccess = nil
      self?.somieTundraSettle(somieTundraParcel, somieTundraGlow: false, somieTundraNote: somieTundraRain.isCancelled ? somieTundraRain.code.message : somieTundraRain.localizedDescription)
    }
    somieTundraCompass.onSuccess = { [weak self] somieTundraBloom in
      // Release the StoreKit callback group before verifying the receipt.
      somieTundraCompass.onFailure = nil
      somieTundraCompass.onSuccess = nil
      guard let self else {
        somieTundraParcel.somieTundraSettle(false)
        return
      }
      let somieTundraSheet = [
        somieTundraMap.somieTundraAmber: somieTundraBloom.transactionID,
        somieTundraMap.somieTundraPearl: somieTundraBloom.receiptBase64,
        somieTundraMap.somieTundraCoral: somieTundraCedar,
      ]
      var somieTundraStream = URLRequest(url: somieTundraMap.somieTundraPath)
      somieTundraStream.httpMethod = somieTundraRune("6Linu7w=")
      somieTundraStream.setValue(somieTundraRune("osPS0s7LwcPWy83MjcjRzcw="), forHTTPHeaderField: somieTundraRune("j8zg4fvq4fui2/b/6g=="))
      somieTundraStream.httpBody = try? JSONSerialization.data(withJSONObject: somieTundraSheet)
      self.somieTundraWander(somieTundraStream) { [weak self] in
        self?.somieTundraSettle(somieTundraParcel, somieTundraGlow: true)
      }
    }
    somieTundraCompass.purchase(productID: somieTundraBirch)
  }

  private func somieTundraWander(_ somieTundraParcel: URLRequest, somieTundraEcho: @escaping () -> Void) {
    somieTundraRiver.dataTask(with: somieTundraParcel) { [weak self] _, somieTundraCloud, somieTundraShadow in
      let somieTundraMark = (somieTundraCloud as? HTTPURLResponse)?.statusCode ?? 0
      DispatchQueue.main.async {
        if somieTundraShadow == nil && (200..<300).contains(somieTundraMark) {
          somieTundraEcho()
        } else {
          // Match Whoglo: retry the same request every second until HTTP 2xx.
          DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.somieTundraWander(somieTundraParcel, somieTundraEcho: somieTundraEcho)
          }
        }
      }
    }.resume()
  }

  private func somieTundraSettle(_ somieTundraParcel: SomiePagePayRequest, somieTundraGlow: Bool, somieTundraNote: String? = nil) {
    // An earlier verification must not dismiss a newer page purchase's HUD.
    if somieTundraLantern === somieTundraParcel {
      SomieHUD.hideLoading()
      somieTundraLantern = nil
      if let somieTundraNote {
        SomieHUD.showToast(somieTundraNote)
      }
    }
    somieTundraParcel.somieTundraSettle(somieTundraGlow)
  }
}

private struct SomieReceiptConfiguration {
  let somieTundraPath: URL
  let somieTundraAmber: String
  let somieTundraPearl: String
  let somieTundraCoral: String

  init?(_ somieTundraMist: Any) {
    guard let somieTundraChart = somieTundraMist as? [String: Any],
      let somieTundraBay = somieTundraChart[somieTundraRune("cBIRAxUlIjw=")] as? String, !somieTundraBay.isEmpty,
      let somieTundraReef = somieTundraChart[somieTundraRune("0LO4tbO7")] as? String, !somieTundraReef.isEmpty,
      let somieTundraPath = URL(string: somieTundraBay + somieTundraReef),
      somieTundraPath.scheme?.lowercased() == somieTundraRune("s9vHx8PA"), let somieTundraIsle = somieTundraPath.host, !somieTundraIsle.isEmpty,
      let somieTundraSand = somieTundraChart[somieTundraRune("yqmir6mhiKWusw==")] as? [String: Any],
      let somieTundraAmber = somieTundraSand[somieTundraRune("wrawo6yxo6G2q62si6Y=")] as? String, !somieTundraAmber.isEmpty,
      let somieTundraPearl = somieTundraSand[somieTundraRune("BXVkfGlqZGE=")] as? String, !somieTundraPearl.isEmpty,
      let somieTundraCoral = somieTundraSand[somieTundraRune("VDc1ODg2NTc/BjEnITgg")] as? String, !somieTundraCoral.isEmpty,
      Set([somieTundraAmber, somieTundraPearl, somieTundraCoral]).count == 3
    else { return nil }
    self.somieTundraPath = somieTundraPath
    self.somieTundraAmber = somieTundraAmber
    self.somieTundraPearl = somieTundraPearl
    self.somieTundraCoral = somieTundraCoral
  }
}

private final class SomieReceiptSessionDelegate: NSObject, URLSessionTaskDelegate {
  func urlSession(
    _ somieTundraRiver: URLSession,
    task somieTundraLeaf: URLSessionTask,
    willPerformHTTPRedirection somieTundraCloud: HTTPURLResponse,
    newRequest somieTundraParcel: URLRequest,
    completionHandler somieTundraWhisper: @escaping (URLRequest?) -> Void
  ) {
    // Retry the configured endpoint instead of forwarding the receipt to a redirect.
    somieTundraWhisper(nil)
  }
}
