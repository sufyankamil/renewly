import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'ocr_service.g.dart';

/// Reads the text on scanned pages, on the device (`docs/architecture.md` §4). Nothing is
/// uploaded, and nothing it returns is ever logged: it is a person's document.
abstract interface class OcrService {
  /// The text of every page in [imagePaths], in page order, pages separated by a blank line.
  /// Empty when nothing could be read: reading is a help, never a reason to fail.
  Future<String> readText(List<String> imagePaths);
}

/// Google ML Kit text recognition (Latin script), running offline on iOS and Android.
class MlKitOcrService implements OcrService {
  const new();

  @override
  Future<String> readText(List<String> imagePaths) async {
    final recognizer = TextRecognizer();
    try {
      final pages = <String>[];
      for (final path in imagePaths) {
        try {
          final result = await recognizer.processImage(InputImage.fromFilePath(path));
          if (result.text.trim().isNotEmpty) pages.add(result.text.trim());
        } on Object {
          // An unreadable page still leaves the others.
        }
      }
      return pages.join('\n\n');
    } finally {
      await recognizer.close();
    }
  }
}

/// Text recognition. Override in tests.
@Riverpod(keepAlive: true)
OcrService ocrService(Ref ref) => const MlKitOcrService();
