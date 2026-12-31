import Flutter
import Foundation

/// The first decoded byte is the per-string XOR key.
private func somieStoreBridgeText(_ encoded: String) -> String {
  guard let data = Data(base64Encoded: encoded), let key = data.first else {
    return String()
  }
  return String(decoding: data.dropFirst().map { $0 ^ key }, as: UTF8.self)
}

/// 只负责 H5/Flutter 与新内购类之间的参数和结果转发。
final class SomiePurchaseBridge {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: somieStoreBridgeText("PWx8b2tkZXJ7V1hRUW5JUk9YflVcU1NYUQ=="),
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(FlutterMethodNotImplemented)
        return
      }
      let data = call.arguments as? [String: Any] ?? [:]
      let productID = data[somieStoreBridgeText("OEhKV1xNW0xxXA==")] as? String ?? data[somieStoreBridgeText("usrI1d7P2c7l094=")] as? String ?? String()
      let requestID = data[somieStoreBridgeText("gvDn8/fn8fbd6+Y=")] as? String ?? data[somieStoreBridgeText("UCI1ISU1IyQZNA==")] as? String ?? String()

      switch call.method {
      case somieStoreBridgeText("DX55bH95XXh/bmVsfmg="):
        self.purchase(productID: productID, requestID: requestID)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  deinit {
    channel.setMethodCallHandler(nil)
  }

  private func purchase(productID: String, requestID: String) {
    let manager = SomiePurchaseManager.shared
    manager.onFailure = { [weak self] failure in
      self?.channel.invokeMethod(somieStoreBridgeText("DX14f25lbH5oS2xkYWhp"), arguments: [
        somieStoreBridgeText("q9nO2t7O2N/0ws8="): requestID,
        somieStoreBridgeText("axsZBA8eCB80Ag8="): failure.productID,
        somieStoreBridgeText("r8LK3NzOyMo="): failure.isCancelled ? failure.code.message : failure.localizedDescription,
        somieStoreBridgeText("za6so66ooaGoqQ=="): failure.isCancelled,
        somieStoreBridgeText("z6ygq6o="): failure.code.rawValue,
      ])
    }
    manager.onSuccess = { [weak self] purchase in
      self?.channel.invokeMethod(somieStoreBridgeText("O0tOSVhTWkheaE5YWF5eX15f"), arguments: [
        somieStoreBridgeText("j/3q/vrq/PvQ5us="): requestID,
        somieStoreBridgeText("TDw+Iyg5LzgTJSg="): purchase.productID,
        somieStoreBridgeText("nOju/fLv/f/o9fPy1fg="): purchase.transactionID,
        somieStoreBridgeText("SjgvKS8jOj4IKzkvfH4="): purchase.receiptBase64,
      ])
    }
    manager.purchase(productID: productID)
  }
}
