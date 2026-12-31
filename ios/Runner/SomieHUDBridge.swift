import Flutter
import Foundation

/// Exposes the shared native HUD to Flutter.
final class SomieHUDBridge {
  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "somie/hud", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let data = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "showLoading":
        SomieHUD.showLoading(data["message"] as? String ?? "Loading...")
      case "hideLoading":
        SomieHUD.hideLoading()
      case "showToast":
        let durationMs = (data["durationMs"] as? NSNumber)?.doubleValue ?? 2000
        SomieHUD.showToast(data["message"] as? String ?? "", duration: durationMs / 1000)
      case "hideToast":
        SomieHUD.hideToast()
      default:
        result(FlutterMethodNotImplemented)
        return
      }
      result(nil)
    }
  }

  deinit {
    channel.setMethodCallHandler(nil)
  }
}
