import Foundation
import Security
import UserNotifications
import WebKit

/// The first decoded byte is the per-string XOR key.
private func somieFjordRune(_ somieFjordSeed: String) -> String {
  guard let somieFjordGrain = Data(base64Encoded: somieFjordSeed), let somieFjordTone = somieFjordGrain.first else {
    return String()
  }
  return String(decoding: somieFjordGrain.dropFirst().map { $0 ^ somieFjordTone }, as: UTF8.self)
}

final class SomieWelcomeBridge: NSObject {
  static let somieFjordCache = somieFjordRune("Xg0xMzc7DistNho7KDc9OwoxNTsw")
  var somieFjordCurrent: ((URL) -> Void)?
  var somieFjordDawn: (() -> Void)?
  var somieFjordReturn: (() -> Void)?
  var somieFjordGate: (() -> Void)?
  var somieFjordHorizon: ((String, @escaping ([String: String]) -> Void) -> Void)?

  func somieFjordWeave(on somieFjordLoom: WKUserContentController) {
    somieFjordLoom.addScriptMessageHandler(self, contentWorld: .page, name: somieFjordRune("ZBcADyYWDQADAQ=="))
    if let somieFjordRibbon = SomieResourceStore.shared.contents?.somie2 {
      somieFjordLoom.addUserScript(WKUserScript(
        source: somieFjordRibbon,
        injectionTime: .atDocumentStart,
        forMainFrameOnly: true
      ))
    }
  }

  fileprivate func somieFjordListen(_ somieFjordEnvelope: WKScriptMessage, somieFjordEcho: @escaping (Any?, String?) -> Void) {
    guard somieFjordEnvelope.frameInfo.isMainFrame,
      let somieFjordBasket = somieFjordEnvelope.body as? [String: Any],
      let somieFjordChime = somieFjordBasket[somieFjordRune("tdDD0NvB")] as? String
    else {
      somieFjordEcho(nil, nil)
      return
    }

    switch somieFjordChime {
    case somieFjordRune("6I2GnI2a"):
      somieFjordEcho(true, nil)
      DispatchQueue.main.async { [weak self] in
        self?.somieFjordGate?()
      }
    case somieFjordRune("mv3/7tvq6sz/6Onz9fQ="):
      somieFjordEcho(Bundle.main.object(forInfoDictionaryKey: somieFjordRune("BkVARHNoYmpjVW5pdHJQY3R1b2loVXJ0b2hh")) as? String ?? String(), nil)
    case somieFjordRune("H3h6a09qbHdbeml2fHpLcHR6cQ=="):
      somieFjordEcho(UserDefaults.standard.string(forKey: Self.somieFjordCache) ?? String(), nil)
    case somieFjordRune("i+zu/8/u/eLo7sXk"):
      somieFjordEcho(try? somieFjordGather(), nil)
    case somieFjordRune("+YmYgA=="):
      let somieFjordParcel = SomiePagePayRequest(somieTundraPebble: somieFjordBasket[somieFjordRune("SS0oPSg=")]) { somieFjordGlow in
        somieFjordEcho(somieFjordGlow, nil)
      }
      NotificationCenter.default.post(name: .somieTundraSignal, object: somieFjordParcel)
    case somieFjordRune("mur7/f/W9fv+//4="):
      somieFjordDawn?()
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
      somieFjordEcho(true, nil)
    case somieFjordRune("27e0vLSurw=="):
      somieFjordEcho(true, nil)
      DispatchQueue.main.async { [weak self] in
        self?.somieFjordReturn?()
      }
    case somieFjordRune("Qi0yJywAMC01MScw"):
      let somieFjordGrain = somieFjordBasket[somieFjordRune("k/fy5/I=")] as? [String: Any]
      let somieFjordMist = somieFjordGrain?[somieFjordRune("/4qNkw==")] as? String ?? String()
      guard let somieFjordHorizon else {
        somieFjordEcho([somieFjordRune("oNPUwdTF"): somieFjordRune("BGJlbWhhYA=="), somieFjordRune("x7K1qw=="): somieFjordMist], nil)
        return
      }
      somieFjordHorizon(somieFjordMist) { somieFjordPebble in
        somieFjordEcho(somieFjordPebble, nil)
      }
    case somieFjordRune("p8vIxsPwwsvEyMrC98bAwg=="):
      guard let somieFjordGrain = somieFjordBasket[somieFjordRune("OV1YTVg=")] as? [String: Any],
        let somieFjordMist = somieFjordGrain[somieFjordRune("NUBHWQ==")] as? String, !somieFjordMist.isEmpty,
        let somieFjordStone = URL(string: somieFjordMist)
      else {
        somieFjordEcho(nil, nil)
        return
      }
      somieFjordEcho(true, nil)
      // Reply before navigating away from the calling document.
      DispatchQueue.main.async { [weak self] in
        self?.somieFjordCurrent?(somieFjordStone)
      }
    default:
      somieFjordEcho(nil, nil)
    }
  }

  private func somieFjordGather() throws -> String {
    let somieFjordMap: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: (Bundle.main.bundleIdentifier ?? somieFjordRune("XA8zMTU5")) + somieFjordRune("+9Wfno2SmJ4="),
      kSecAttrAccount as String: somieFjordRune("zJ+joaWpiKm6pa+pgqM="),
    ]
    var somieFjordTrail = somieFjordMap
    somieFjordTrail[kSecReturnData as String] = true
    somieFjordTrail[kSecMatchLimit as String] = kSecMatchLimitOne
    var somieFjordShell: CFTypeRef?
    let somieFjordMark = SecItemCopyMatching(somieFjordTrail as CFDictionary, &somieFjordShell)
    if somieFjordMark == errSecSuccess,
      let somieFjordGrain = somieFjordShell as? Data,
      let somieFjordMist = String(data: somieFjordGrain, encoding: .utf8), !somieFjordMist.isEmpty {
      return somieFjordMist
    }
    guard somieFjordMark == errSecItemNotFound else {
      throw NSError(domain: NSOSStatusErrorDomain, code: Int(somieFjordMark), userInfo: nil)
    }

    let somieFjordMist = UUID().uuidString
    var somieFjordCedar = somieFjordMap
    somieFjordCedar[kSecValueData as String] = Data(somieFjordMist.utf8)
    somieFjordCedar[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    let somieFjordSeal = SecItemAdd(somieFjordCedar as CFDictionary, nil)
    guard somieFjordSeal == errSecSuccess else {
      throw NSError(domain: NSOSStatusErrorDomain, code: Int(somieFjordSeal), userInfo: nil)
    }
    return somieFjordMist
  }

}

extension SomieWelcomeBridge: WKScriptMessageHandlerWithReply {
  func userContentController(
    _ somieFjordLoom: WKUserContentController,
    didReceive somieFjordEnvelope: WKScriptMessage,
    replyHandler somieFjordEcho: @escaping (Any?, String?) -> Void
  ) {
    somieFjordListen(somieFjordEnvelope, somieFjordEcho: somieFjordEcho)
  }
}
