import Flutter
import UIKit
import Vision

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets flutter_local_notifications show reminders while the app is open.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RenewlyOcr") {
      ScanTextReader.register(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RenewlyBackup") {
      ICloudBackup.register(messenger: registrar.messenger())
    }
  }
}

/// Reads the text on scanned pages with Apple's Vision framework, on the device (#62). Nothing
/// is uploaded, and the text is never logged.
enum ScanTextReader {
  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "renewly/ocr", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "readText" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let paths = (call.arguments as? [String: Any])?["paths"] as? [String] ?? []
      DispatchQueue.global(qos: .userInitiated).async {
        let text = paths.compactMap(readPage).joined(separator: "\n\n")
        DispatchQueue.main.async { result(text) }
      }
    }
  }

  /// The page's lines, top to bottom, or nil when nothing could be read.
  private static func readPage(_ path: String) -> String? {
    guard let image = UIImage(contentsOfFile: path)?.cgImage else { return nil }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.usesLanguageCorrection = false  // Dates and codes, not prose.
    do {
      try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
    } catch {
      return nil
    }
    let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
    let text = lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    return text.isEmpty ? nil : text
  }
}

/// Keeps the backup file in the user's own iCloud Drive (#65), in the app's ubiquity container
/// (`Runner.entitlements`). The file sits outside the container's Documents folder, so it
/// isn't listed in the Files app. Nothing is logged.
/// Lets the backup code throw the error it hands back to Dart.
extension FlutterError: @retroactive Error {}

enum ICloudBackup {
  private static let fileName = "renewly-backup.zip"
  private static let queue = DispatchQueue(label: "renewly.backup", qos: .userInitiated)

  static func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "renewly/backup", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      let path = (call.arguments as? [String: Any])?["path"] as? String
      queue.async {
        let reply: Any?
        do {
          switch call.method {
          case "info": reply = try info()
          case "upload": try upload(from: path); reply = nil
          case "download": try download(to: path); reply = nil
          default: reply = FlutterMethodNotImplemented
          }
        } catch let error as FlutterError {
          reply = error
        } catch {
          reply = FlutterError(code: "failed", message: nil, details: nil)
        }
        DispatchQueue.main.async { result(reply) }
      }
    }
  }

  /// The backup's place in iCloud. Nil container: iCloud Drive is off, or no iCloud account.
  private static func backupURL() throws -> URL {
    guard let container = FileManager.default.url(forUbiquityContainerIdentifier: nil) else {
      throw FlutterError(code: "unavailable", message: nil, details: nil)
    }
    let folder = container.appendingPathComponent("Backups", isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder.appendingPathComponent(fileName)
  }

  private static func info() throws -> [String: Any]? {
    let url = try backupURL()
    guard FileManager.default.fileExists(atPath: url.path) else { return nil }
    let values = try url.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
    var info: [String: Any] = [
      "modifiedAt": Int((values.contentModificationDate ?? Date()).timeIntervalSince1970 * 1000)
    ]
    if let size = values.fileSize { info["size"] = size }
    return info
  }

  private static func upload(from path: String?) throws {
    guard let path else { throw FlutterError(code: "failed", message: nil, details: nil) }
    let source = URL(fileURLWithPath: path)
    let target = try backupURL()
    var coordinationError: NSError?
    var copyError: Error?
    NSFileCoordinator().coordinate(
      writingItemAt: target, options: .forReplacing, error: &coordinationError
    ) { url in
      do {
        if FileManager.default.fileExists(atPath: url.path) {
          _ = try FileManager.default.replaceItemAt(url, withItemAt: copyOf(source))
        } else {
          try FileManager.default.copyItem(at: source, to: url)
        }
      } catch {
        copyError = error
      }
    }
    if coordinationError != nil || copyError != nil {
      throw FlutterError(code: "failed", message: nil, details: nil)
    }
  }

  /// replaceItemAt moves its source, so it gets a copy and the caller's file stays.
  private static func copyOf(_ source: URL) throws -> URL {
    let copy = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString + ".zip")
    try FileManager.default.copyItem(at: source, to: copy)
    return copy
  }

  private static func download(to path: String?) throws {
    guard let path else { throw FlutterError(code: "failed", message: nil, details: nil) }
    let source = try backupURL()
    guard FileManager.default.fileExists(atPath: source.path) else {
      throw FlutterError(code: "not_found", message: nil, details: nil)
    }
    // A backup made on another device may not be on this one yet: wait for it (2 minutes).
    try? FileManager.default.startDownloadingUbiquitousItem(at: source)
    let deadline = Date().addingTimeInterval(120)
    while Date() < deadline {
      let status = try? source.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
        .ubiquitousItemDownloadingStatus
      if status == nil || status == .current { break }
      Thread.sleep(forTimeInterval: 0.5)
    }
    let destination = URL(fileURLWithPath: path)
    var coordinationError: NSError?
    var copyError: Error?
    NSFileCoordinator().coordinate(readingItemAt: source, options: [], error: &coordinationError) {
      url in
      do {
        try? FileManager.default.removeItem(at: destination)
        try FileManager.default.copyItem(at: url, to: destination)
      } catch {
        copyError = error
      }
    }
    if coordinationError != nil || copyError != nil {
      throw FlutterError(code: "failed", message: nil, details: nil)
    }
  }
}
