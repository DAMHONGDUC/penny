import Flutter
import Photos
import UIKit
import Vision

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyPhotos") {
      PhotosChannel.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyText") {
      TextChannel.register(with: registrar.messenger())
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

/// Saves a picture to Photos: add-only to Recents, or read-write into a "Penny" album made once and remembered by its identifier.
enum PhotosChannel {
  static let albumTitle = "Penny"
  static let albumKey = "penny.photos.albumId"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/photos", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      guard call.method == "save",
            let args = call.arguments as? [String: Any],
            let data = (args["bytes"] as? FlutterStandardTypedData)?.data else {
        result(FlutterMethodNotImplemented)
        return
      }
      let album = args["album"] as? Bool ?? false
      let takenAt = (args["takenAt"] as? NSNumber).map { Date(timeIntervalSince1970: $0.doubleValue / 1000) }

      PHPhotoLibrary.requestAuthorization(for: album ? .readWrite : .addOnly) { status in
        let full = status == .authorized
        let allowed = full || status == .limited

        guard allowed else {
          DispatchQueue.main.async { result("denied") }
          return
        }
        save(data, takenAt: takenAt, intoAlbum: album && full) { outcome in
          DispatchQueue.main.async { result(outcome) }
        }
      }
    }
  }

  private static func save(_ data: Data, takenAt: Date?, intoAlbum: Bool, done: @escaping (Any?) -> Void) {
    let collection = intoAlbum ? pennyAlbum() : nil

    PHPhotoLibrary.shared().performChanges({
      let request = PHAssetCreationRequest.forAsset()

      request.addResource(with: .photo, data: data, options: nil)
      request.creationDate = takenAt ?? Date()
      if let collection, let placeholder = request.placeholderForCreatedAsset {
        PHAssetCollectionChangeRequest(for: collection)?.addAssets([placeholder] as NSArray)
      }
    }) { ok, error in
      if ok {
        done(collection == nil ? "recents" : "album")
      } else {
        done(FlutterError(code: "photos", message: error?.localizedDescription, details: nil))
      }
    }
  }

  /// The album made last time, or a new one; nil when it cannot be made (the picture still goes to Recents).
  private static func pennyAlbum() -> PHAssetCollection? {
    if let id = UserDefaults.standard.string(forKey: albumKey),
       let found = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject {
      return found
    }
    var id: String?

    try? PHPhotoLibrary.shared().performChangesAndWait {
      id = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: albumTitle).placeholderForCreatedAssetCollection.localIdentifier
    }
    guard let id else { return nil }
    UserDefaults.standard.set(id, forKey: albumKey)

    return PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject
  }
}

/// Reads the text of a picture on the device with Apple Vision: nothing leaves the phone and no SDK is added.
enum TextChannel {
  static let languages = ["vi-VN", "en-US"]

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/text", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      guard call.method == "read", let path = call.arguments as? String,
            let image = UIImage(contentsOfFile: path)?.cgImage else {
        result(FlutterError(code: "text", message: "no image", details: nil))
        return
      }
      let request = VNRecognizeTextRequest { request, error in
        let lines = (request.results as? [VNRecognizedTextObservation])?.compactMap { $0.topCandidates(1).first?.string } ?? []

        DispatchQueue.main.async {
          if let error {
            result(FlutterError(code: "text", message: error.localizedDescription, details: nil))
          } else {
            result(lines)
          }
        }
      }

      request.recognitionLevel = .accurate
      request.recognitionLanguages = languages
      request.usesLanguageCorrection = false
      DispatchQueue.global(qos: .userInitiated).async {
        do {
          try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        } catch {
          DispatchQueue.main.async { result(FlutterError(code: "text", message: error.localizedDescription, details: nil)) }
        }
      }
    }
  }
}
