import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets bill and budget notices show while Penny is open.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyOsBackup") {
      OsBackupChannel.register(with: registrar.messenger())
    }
  }
}

/// Flags Documents (database and bill photos) in or out of iCloud and computer backups; a flag on a folder covers what is in it.
enum OsBackupChannel {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/os_backup", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      guard call.method == "setIncluded", let included = call.arguments as? Bool else {
        result(FlutterMethodNotImplemented)
        return
      }
      do {
        var folder = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        var values = URLResourceValues()

        values.isExcludedFromBackup = !included
        try folder.setResourceValues(values)
        result(nil)
      } catch {
        result(FlutterError(code: "os_backup", message: error.localizedDescription, details: nil))
      }
    }
  }
}
