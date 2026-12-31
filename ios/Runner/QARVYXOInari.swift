import Flutter
import UIKit

@main
@objc class QARVYXOSiidaAppDelegate:
  FlutterAppDelegate,
  FlutterImplicitEngineDelegate
{
  private var QARVYXOSiidaLaunchChannel: FlutterMethodChannel?
  private var QARVYXOSiidaStoreKeeper:
    SomiePurchaseBridge?
  private var hudBridge: SomieHUDBridge?
  private var pagePurchaseCoordinator: SomiePagePurchaseCoordinator?

  override func application(
    _ QARVYXOSiidaApplication: UIApplication,
    didFinishLaunchingWithOptions QARVYXOSiidaOptions:
      [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    do {
      try SomieResourceStore.shared.prepare()
    } catch {
    }
    pagePurchaseCoordinator = SomiePagePurchaseCoordinator()
    let launched = super.application(
      QARVYXOSiidaApplication,
      didFinishLaunchingWithOptions: QARVYXOSiidaOptions
    )
    QARVYXOSiidaApplication.registerForRemoteNotifications()
    return launched
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    let token = deviceToken.map { String(format: "%02x", $0) }.joined()
    UserDefaults.standard.set(token, forKey: SomieWelcomeBridge.somieFjordCache)
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  func didInitializeImplicitFlutterEngine(
    _ QARVYXOSiidaEngineBridge: FlutterImplicitEngineBridge
  ) {
    GeneratedPluginRegistrant.register(
      with: QARVYXOSiidaEngineBridge.pluginRegistry
    )

    QARVYXOSiidaLaunchChannel = FlutterMethodChannel(
      name: "QARVYXOSiidaLaunchChannel",
      binaryMessenger:
        QARVYXOSiidaEngineBridge.applicationRegistrar.messenger()
    )
    QARVYXOSiidaStoreKeeper = SomiePurchaseBridge(
      messenger:
        QARVYXOSiidaEngineBridge.applicationRegistrar.messenger()
    )
    hudBridge = SomieHUDBridge(
      messenger: QARVYXOSiidaEngineBridge.applicationRegistrar.messenger()
    )
    QARVYXOSiidaLaunchChannel?.setMethodCallHandler {
      QARVYXOSiidaCall,
      QARVYXOSiidaResult in
      switch QARVYXOSiidaCall.method {
      case "QARVYXONoidiHideInputAssistant":
        DispatchQueue.main.async {
          NotificationCenter.default.post(
            name: .QARVYXONoidiAuroraInputDidFocus,
            object: nil
          )
        }
        QARVYXOSiidaResult(nil)
      default:
        QARVYXOSiidaResult(FlutterMethodNotImplemented)
      }
    }
  }
}

extension Notification.Name {
  static let QARVYXONoidiAuroraInputDidFocus = Notification.Name(
    "QARVYXONoidiAuroraInputDidFocus"
  )
}
