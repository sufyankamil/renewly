import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ocr_service.g.dart';

/// Reads the text on scanned pages, on the device (`docs/architecture.md` §4). Nothing is
/// uploaded, and nothing it returns is ever logged: it is a person's document.
abstract interface class OcrService {
  /// The text of every page in [imagePaths], in page order, pages separated by a blank line.
  /// Empty when nothing could be read: reading is a help, never a reason to fail.
  Future<String> readText(List<String> imagePaths);
}

/// The platform's own text recognition: Apple Vision on iOS, Google ML Kit (Latin model,
/// bundled) on Android. Both run offline. See `ios/Runner/AppDelegate.swift` and
/// `android/.../MainActivity.kt`.
class PlatformOcrService implements OcrService {
  const new();

  static const _channel = MethodChannel('renewly/ocr');

  @override
  Future<String> readText(List<String> imagePaths) async {
    if (imagePaths.isEmpty) return '';
    try {
      return await _channel.invokeMethod<String>('readText', {'paths': imagePaths}) ?? '';
    } on Object {
      // Not available (tests, desktop) or failed: the form is left to fill in.
      return '';
    }
  }
}

/// Text recognition. Override in tests.
@Riverpod(keepAlive: true)
OcrService ocrService(Ref ref) => const PlatformOcrService();
