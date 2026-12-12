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
