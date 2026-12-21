import Flutter
import QuickLook
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Countdown reminders show while the app is open too, and taps reach flutter_local_notifications.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "TripsFileOpener") {
      FileOpener.shared.register(with: registrar)
    }
  }
}

/// Shows a downloaded document (PDF or image) in Quick Look, on the `trips/files` channel.
final class FileOpener: NSObject, QLPreviewControllerDataSource {
  static let shared = FileOpener()
  private var url: URL?

  func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "trips/files", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "open", let args = call.arguments as? [String: Any], let path = args["path"] as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(self?.open(URL(fileURLWithPath: path)) ?? false)
    }
  }

  private func open(_ url: URL) -> Bool {
    let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }
    guard var top = (windows.first { $0.isKeyWindow } ?? windows.first)?.rootViewController else { return false }
    while let presented = top.presentedViewController { top = presented }
    self.url = url
    let preview = QLPreviewController()
    preview.dataSource = self
    top.present(preview, animated: true)
    return true
  }

  func numberOfPreviewItems(in controller: QLPreviewController) -> Int { url == nil ? 0 : 1 }

  func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
    return (url ?? URL(fileURLWithPath: "/")) as NSURL
  }
}
