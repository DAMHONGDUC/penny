import AVFoundation
import AudioToolbox
import CoreLocation
import CryptoKit
import Flutter
import Photos
import Security
import Speech
import UIKit
import Vision
import WidgetKit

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennySound") {
      SoundChannel.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyInbox") {
      InboxChannel.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennySecureEnclave") {
      SecureEnclaveChannel.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyPermissions") {
      PermissionsChannel.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyWidget") {
      WidgetChannel.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyVoice") {
      VoiceChannel.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PennyLocation") {
      LocationChannel.register(with: registrar.messenger())
    }
  }
}

/// Where a permission stands ("granted", "undetermined", "denied"), the camera, photos and location dialogs, and Penny's page in Settings.
/// Notifications are asked through flutter_local_notifications; only their status is read here.
enum PermissionsChannel {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/permissions", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      let kind = call.arguments as? String ?? ""

      switch call.method {
      case "status":
        status(kind) { state in DispatchQueue.main.async { result(state) } }
      case "request":
        request(kind) { granted in DispatchQueue.main.async { result(granted) } }
      case "openSettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  static func status(_ kind: String, done: @escaping (String) -> Void) {
    switch kind {
    case "notifications":
      UNUserNotificationCenter.current().getNotificationSettings { settings in
        switch settings.authorizationStatus {
        case .notDetermined: done("undetermined")
        case .denied: done("denied")
        default: done("granted")
        }
      }
    case "camera":
      switch AVCaptureDevice.authorizationStatus(for: .video) {
      case .notDetermined: done("undetermined")
      case .authorized: done("granted")
      default: done("denied")
      }
    case "photos":
      switch PHPhotoLibrary.authorizationStatus(for: .addOnly) {
      case .notDetermined: done("undetermined")
      case .authorized, .limited: done("granted")
      default: done("denied")
      }
    case "location":
      switch CLLocationManager().authorizationStatus {
      case .notDetermined: done("undetermined")
      case .authorizedWhenInUse, .authorizedAlways: done("granted")
      default: done("denied")
      }
    case "voice":
      done(voiceStatus())
    default:
      done("granted")
    }
  }

  /// Speech needs two answers, the microphone's and the recogniser's: one refusal is enough to stop it.
  private static func voiceStatus() -> String {
    let microphone = AVCaptureDevice.authorizationStatus(for: .audio)
    let speech = SFSpeechRecognizer.authorizationStatus()

    if [.denied, .restricted].contains(microphone) || [.denied, .restricted].contains(speech) { return "denied" }

    return microphone == .authorized && speech == .authorized ? "granted" : "undetermined"
  }

  static func request(_ kind: String, done: @escaping (Bool) -> Void) {
    switch kind {
    case "camera":
      AVCaptureDevice.requestAccess(for: .video, completionHandler: done)
    case "photos":
      PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in done(status == .authorized || status == .limited) }
    case "location":
      LocationRequest.start { request in request.askPermission(done) }
    case "voice":
      AVCaptureDevice.requestAccess(for: .audio) { allowed in
        guard allowed else { return done(false) }
        SFSpeechRecognizer.requestAuthorization { status in done(status == .authorized) }
      }
    default:
      done(false)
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
      guard ["read", "readRows"].contains(call.method), let path = call.arguments as? String,
            let image = UIImage(contentsOfFile: path)?.cgImage else {
        result(FlutterError(code: "text", message: "no image", details: nil))
        return
      }
      let request = VNRecognizeTextRequest { request, error in
        let found = (request.results as? [VNRecognizedTextObservation]) ?? []
        let lines = call.method == "readRows" ? rows(of: found) : found.compactMap { $0.topCandidates(1).first?.string }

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

  /// One line per printed row, left to right: Vision returns a bill's price column apart from its names.
  private static func rows(of found: [VNRecognizedTextObservation]) -> [String] {
    var rows = [[VNRecognizedTextObservation]]()

    for text in found.sorted(by: { $0.boundingBox.midY > $1.boundingBox.midY }) {
      if let first = rows.last?.first,
         abs(first.boundingBox.midY - text.boundingBox.midY) < min(first.boundingBox.height, text.boundingBox.height) / 2 {
        rows[rows.count - 1].append(text)
      } else {
        rows.append([text])
      }
    }

    return rows.map { row in
      row.sorted { $0.boundingBox.minX < $1.boundingBox.minX }.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "  ")
    }
  }
}

/// A short sound from the app's assets. System sounds follow the silent switch and do not stop the user's music.
enum SoundChannel {
  private static var sounds = [String: SystemSoundID]()

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "penny/sound", binaryMessenger: registrar.messenger())

    channel.setMethodCallHandler { call, result in
      guard call.method == "play", let asset = call.arguments as? String,
            let sound = sound(asset, key: registrar.lookupKey(forAsset: asset)) else {
        result(FlutterError(code: "sound", message: "no sound", details: nil))
        return
      }
      AudioServicesPlaySystemSound(sound)
      result(nil)
    }
  }

  private static func sound(_ asset: String, key: String) -> SystemSoundID? {
    if let known = sounds[asset] { return known }
    guard let url = Bundle.main.url(forResource: key, withExtension: nil) else { return nil }
    var id: SystemSoundID = 0

    guard AudioServicesCreateSystemSoundID(url as CFURL, &id) == kAudioServicesNoError else { return nil }
    sounds[asset] = id

    return id
  }
}

/// Speech to text for the quick note: "listen" answers with the whole text once the user stops, "partial" and
/// "level" (0 to 1, how loud) go out on the way.
enum VoiceChannel {
  private static var listener: VoiceListener?

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/voice", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "listen":
        listener?.finish()
        let next = VoiceListener(
          onPartial: { channel.invokeMethod("partial", arguments: $0) },
          onLevel: { channel.invokeMethod("level", arguments: $0) },
          onEnd: { text, error in
            result(error.map { FlutterError(code: "voice", message: $0, details: nil) } ?? text)
          }
        )
        listener = next
        next.start(locale: Locale(identifier: call.arguments as? String ?? "vi-VN"))
      case "stop":
        listener?.stop()
        result(nil)
      case "cancel":
        listener?.finish()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

/// One stretch of listening. It ends by itself after a silence, and the sound is never written to a file.
final class VoiceListener {
  /// Time to start talking, then the pause that ends a sentence, then how long the last words may take.
  private static let firstWords: TimeInterval = 6
  private static let pause: TimeInterval = 2
  private static let lastWords: TimeInterval = 1.5
  /// In dBFS.
  private static let quiet = -50.0
  private static let loud = -18.0

  private let engine = AVAudioEngine()
  private let request = SFSpeechAudioBufferRecognitionRequest()
  private let onPartial: (String) -> Void
  private let onLevel: (Double) -> Void
  private let onEnd: (String, String?) -> Void
  private var task: SFSpeechRecognitionTask?
  private var recognizer: SFSpeechRecognizer?
  private var timer: Timer?
  private var background: NSObjectProtocol?
  private var text = ""
  private var ended = false
  private var stopping = false

  init(onPartial: @escaping (String) -> Void, onLevel: @escaping (Double) -> Void, onEnd: @escaping (String, String?) -> Void) {
    self.onPartial = onPartial
    self.onLevel = onLevel
    self.onEnd = onEnd
  }

  func start(locale: Locale) {
    guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable else { return finish("recogniser not available") }
    self.recognizer = recognizer
    request.shouldReportPartialResults = true
    request.taskHint = .dictation
    // Kept on the phone wherever it can; else Apple's servers do it, as the permission text says.
    request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
    do {
      let session = AVAudioSession.sharedInstance()

      try session.setCategory(.record, mode: .measurement, options: .duckOthers)
      // Off by default while recording, and the X answers with a tick.
      try session.setAllowHapticsAndSystemSoundsDuringRecording(true)
      try session.setActive(true, options: .notifyOthersOnDeactivation)
      let input = engine.inputNode
      let format = input.outputFormat(forBus: 0)

      // Tapping an input that is not there raises an exception Swift cannot catch.
      guard format.sampleRate > 0, format.channelCount > 0 else { return finish("no microphone") }
      input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self, request] buffer, _ in
        request.append(buffer)
        let level = Self.level(of: buffer)
        DispatchQueue.main.async {
          guard let self, !self.ended, !self.stopping else { return }
          self.onLevel(level)
        }
      }
      engine.prepare()
      try engine.start()
    } catch {
      return finish(error.localizedDescription)
    }
    task = recognizer.recognitionTask(with: request) { [weak self] result, error in
      DispatchQueue.main.async { self?.heard(result, error) }
    }
    background = NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
      self?.finish()
    }
    wait(Self.firstWords) { $0.stop() }
  }

  /// Closes the microphone and waits a moment for the last words.
  func stop() {
    guard !ended, !stopping else { return }
    stopping = true
    closeMicrophone()
    request.endAudio()
    wait(Self.lastWords) { $0.finish() }
  }

  /// Ends now with what was heard so far; [problem] counts only when nothing was.
  func finish(_ problem: String? = nil) {
    guard !ended else { return }
    ended = true
    timer?.invalidate()
    background.map(NotificationCenter.default.removeObserver)
    closeMicrophone()
    task?.cancel()
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    // Back to the default, so the notice sounds play as before.
    try? AVAudioSession.sharedInstance().setCategory(.soloAmbient, mode: .default)
    onEnd(text, text.isEmpty ? problem : nil)
  }

  private func heard(_ result: SFSpeechRecognitionResult?, _ error: Error?) {
    guard !ended else { return }
    if let result {
      let heard = result.bestTranscription.formattedString

      if !heard.isEmpty, heard != text {
        text = heard
        onPartial(heard)
        if !stopping { wait(Self.pause) { $0.stop() } }
      }
      if result.isFinal { return finish() }
    }
    // Stopping without a word is reported as an error too, and is none.
    if let error { finish(stopping ? nil : error.localizedDescription) }
  }

  /// The buffer's loudness, a quiet room as 0 and a voice close to the phone as 1.
  private static func level(of buffer: AVAudioPCMBuffer) -> Double {
    guard let samples = buffer.floatChannelData?[0], buffer.frameLength > 0 else { return 0 }
    var sum: Float = 0

    for index in 0..<Int(buffer.frameLength) { sum += samples[index] * samples[index] }
    let decibels = 10 * log10(Double(sum) / Double(buffer.frameLength) + 1e-10)

    return min(max((decibels - quiet) / (loud - quiet), 0), 1)
  }

  private func closeMicrophone() {
    guard engine.isRunning else { return }
    engine.stop()
    engine.inputNode.removeTap(onBus: 0)
  }

  private func wait(_ seconds: TimeInterval, then act: @escaping (VoiceListener) -> Void) {
    timer?.invalidate()
    timer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
      if let self { act(self) }
    }
  }
}

/// The phone's position, once per call, with the name of the place there. Naming asks Apple's geocoder, so it needs the network;
/// without it the coordinates come back alone.
enum LocationChannel {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/location", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      guard call.method == "current" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let locale = (call.arguments as? String).map { Locale(identifier: $0) }

      LocationRequest.start { request in
        request.locate { location, error in
          guard let location else {
            result(FlutterError(code: "location", message: error?.localizedDescription, details: nil))
            return
          }
          CLGeocoder().reverseGeocodeLocation(location, preferredLocale: locale) { places, _ in
            var values: [String: Any] = ["latitude": location.coordinate.latitude, "longitude": location.coordinate.longitude]

            if let name = places?.first.flatMap({ Self.name(of: $0) }) { values["name"] = name }
            DispatchQueue.main.async { result(values) }
          }
        }
      }
    }
  }

  /// "12 Lê Lợi, Bến Nghé": the street address or landmark, then the area it is in.
  private static func name(of place: CLPlacemark) -> String? {
    var parts = [String]()

    for part in [place.name, place.subLocality ?? place.locality].compactMap({ $0 }) where !parts.contains(part) { parts.append(part) }

    return parts.isEmpty ? nil : parts.joined(separator: ", ")
  }
}

/// One question to CLLocationManager, which answers through a delegate: it keeps itself alive until it has answered, once.
final class LocationRequest: NSObject, CLLocationManagerDelegate {
  private static var active = Set<LocationRequest>()

  private let manager = CLLocationManager()
  private var onPermission: ((Bool) -> Void)?
  private var onLocation: ((CLLocation?, Error?) -> Void)?

  static func start(_ ask: (LocationRequest) -> Void) {
    let request = LocationRequest()

    active.insert(request)
    ask(request)
  }

  func askPermission(_ done: @escaping (Bool) -> Void) {
    onPermission = done
    manager.delegate = self
    manager.requestWhenInUseAuthorization()
  }

  func locate(_ done: @escaping (CLLocation?, Error?) -> Void) {
    onLocation = done
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    manager.requestLocation()
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    // Also called as the delegate is set, before the user has answered.
    guard let done = onPermission, manager.authorizationStatus != .notDetermined else { return }
    onPermission = nil
    done(manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways)
    Self.active.remove(self)
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    answer(locations.last, nil)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    answer(nil, error)
  }

  private func answer(_ location: CLLocation?, _ error: Error?) {
    guard let done = onLocation else { return }
    onLocation = nil
    done(location, error)
    Self.active.remove(self)
  }
}

/// The home screen widget's numbers: Flutter sends them formatted, they go to the App Group, the widget reloads.
enum WidgetChannel {
  static let key = "widget"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/widget", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      guard call.method == "update", let values = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      UserDefaults(suiteName: InboxChannel.group)?.set(values, forKey: key)
      if #available(iOS 14.0, *) { WidgetCenter.shared.reloadAllTimelines() }
      result(nil)
    }
  }
}

/// Receipts the PennyShare extension left in the App Group inbox: moved into the app's temp folder and handed to Flutter once.
enum InboxChannel {
  static let group = "group.app.dd.penny"
  static let inbox = "inbox"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/inbox", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      guard call.method == "take" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else {
        result([String]())
        return
      }
      let source = root.appendingPathComponent(inbox, isDirectory: true)
      let target = FileManager.default.temporaryDirectory.appendingPathComponent(inbox, isDirectory: true)

      do {
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        let files = (try? FileManager.default.contentsOfDirectory(at: source, includingPropertiesForKeys: [.creationDateKey])) ?? []
        var taken = [String]()

        for file in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
          let moved = target.appendingPathComponent(file.lastPathComponent)

          try? FileManager.default.removeItem(at: moved)
          try FileManager.default.moveItem(at: file, to: moved)
          taken.append(moved.path)
        }
        result(taken)
      } catch {
        result(FlutterError(code: "inbox", message: error.localizedDescription, details: nil))
      }
    }
  }
}

/// The device key of cloud mode (PLAN.md §2.1): P-256 in the Secure Enclave, never leaving this device.
/// Signing asks for nothing; Face ID belongs to the app lock, when the user turned it on. The public half leaves the device as X9.63 (65 bytes).
enum SecureEnclaveChannel {
  static let tag = Data("app.dd.penny.device.v2".utf8)
  /// The key of builds up to 28, tied to Face ID: never used again, only deleted.
  static let oldTag = Data("app.dd.penny.device".utf8)
  static let algorithm = SecKeyAlgorithm.ecdsaSignatureMessageX962SHA256

  /// CryptoKit says yes on a simulator too, but that device unlocks through `devUnlock`.
  static var isAvailable: Bool {
    #if targetEnvironment(simulator)
      return false
    #else
      return SecureEnclave.isAvailable
    #endif
  }

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "penny/secure_enclave", binaryMessenger: messenger)

    channel.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]

      switch call.method {
      case "isAvailable":
        result(isAvailable)
      case "createKey":
        result(createKey())
      case "deleteKey":
        deleteKey()
        result(nil)
      case "sign":
        guard let nonce = (args["nonce"] as? FlutterStandardTypedData)?.data else {
          result(FlutterError(code: "bad_args", message: "nonce", details: nil))
          return
        }
        // The Secure Enclave can take a moment, so it runs off the main thread.
        DispatchQueue.global(qos: .userInitiated).async {
          let outcome = sign(nonce)
          DispatchQueue.main.async { result(outcome) }
        }
      case "verifyLocal":
        guard let nonce = (args["nonce"] as? FlutterStandardTypedData)?.data, let signature = (args["signature"] as? FlutterStandardTypedData)?.data else {
          result(FlutterError(code: "bad_args", message: "nonce, signature", details: nil))
          return
        }
        result(verifyLocal(nonce, signature: signature))
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// Replaces any old key; returns the public key, or an error when there is no Secure Enclave.
  static func createKey() -> Any {
    guard isAvailable else { return FlutterError(code: "unavailable", message: "no Secure Enclave", details: nil) }
    deleteKey()
    var error: Unmanaged<CFError>?

    guard let access = SecAccessControlCreateWithFlags(kCFAllocatorDefault, kSecAttrAccessibleWhenUnlockedThisDeviceOnly, .privateKeyUsage, &error) else {
      return FlutterError(code: "failed", message: "access control: \(String(describing: error?.takeRetainedValue()))", details: nil)
    }
    let attributes: [String: Any] = [
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecAttrKeySizeInBits as String: 256,
      kSecAttrTokenID as String: kSecAttrTokenIDSecureEnclave,
      kSecPrivateKeyAttrs as String: [
        kSecAttrIsPermanent as String: true,
        kSecAttrApplicationTag as String: tag,
        kSecAttrAccessControl as String: access,
      ],
    ]

    guard let key = SecKeyCreateRandomKey(attributes as CFDictionary, &error), let publicKey = SecKeyCopyPublicKey(key),
      let exported = SecKeyCopyExternalRepresentation(publicKey, &error) as Data?
    else {
      return FlutterError(code: "failed", message: "create: \(String(describing: error?.takeRetainedValue()))", details: nil)
    }

    return FlutterStandardTypedData(bytes: exported)
  }

  static func deleteKey() {
    for each in [tag, oldTag] {
      SecItemDelete([kSecClass as String: kSecClassKey, kSecAttrApplicationTag as String: each] as CFDictionary)
    }
  }

  /// A DER signature of the nonce. "missing" means the key is gone (reinstall, or only the old one is there):
  /// the app signs in again and registers a new key.
  static func sign(_ nonce: Data) -> Any {
    guard let key = privateKey() else { return FlutterError(code: "missing", message: "no device key", details: nil) }
    var error: Unmanaged<CFError>?

    guard let signature = SecKeyCreateSignature(key, algorithm, nonce as CFData, &error) as Data? else {
      let failure = error?.takeRetainedValue()

      return FlutterError(code: "failed", message: "sign: \(String(describing: failure))", details: failure.map { CFErrorGetCode($0) })
    }

    return FlutterStandardTypedData(bytes: signature)
  }

  /// The offline unlock: the signature checked with this device's own public key.
  static func verifyLocal(_ nonce: Data, signature: Data) -> Bool {
    guard let key = privateKey(), let publicKey = SecKeyCopyPublicKey(key) else { return false }
    var error: Unmanaged<CFError>?

    return SecKeyVerifySignature(publicKey, algorithm, nonce as CFData, signature as CFData, &error)
  }

  static func privateKey() -> SecKey? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassKey,
      kSecAttrApplicationTag as String: tag,
      kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
      kSecReturnRef as String: true,
    ]
    var item: CFTypeRef?

    guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let item else { return nil }

    return (item as! SecKey)
  }
}
