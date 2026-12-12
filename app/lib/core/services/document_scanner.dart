import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_scanner.g.dart';

/// Where the pages of a new document come from (`s-add`).
enum ScanSource {
  /// The platform document scanner (`s-scan`): edge detection, crop, several pages.
  camera,

  /// Existing photos, cropped like a scan.
  photos,
}

/// The scanner couldn't be opened, or failed part way.
class ScanFailedException implements Exception {
  const new({this.permissionDenied = false});

  /// The user refused camera access, so only Settings can turn it back on.
  final bool permissionDenied;
}

/// Opens the platform's document scanner: VisionKit on iOS, ML Kit on Android.
///
/// The pages are images the scanner owns, often in a cache the system may clear, so callers
/// move them into their own storage straight away (`ScanStore`).
abstract interface class DocumentScanner {
  /// The scanned pages' file paths in page order, or null when the user cancelled. Throws
  /// [ScanFailedException].
  Future<List<String>?> scan(ScanSource source);
}

class PluginDocumentScanner implements DocumentScanner {
  const new();

  /// More pages than any real document has. Keeps one scan from filling the phone.
  static const maxPages = 20;

  @override
  Future<List<String>?> scan(ScanSource source) async {
    try {
      final result = await CunningDocumentScanner.scanDocuments(
        noOfPages: maxPages,
        scannerSource: switch (source) {
          ScanSource.camera => ScannerSource.camera,
          ScanSource.photos => ScannerSource.gallery,
        },
        // JPEG instead of the default PNG: a page is a fraction of the size, and still sharp
        // enough to read.
        iosScannerOptions: IosScannerOptions(
          imageFormat: IosImageFormat.jpg,
          jpgCompressionQuality: 0.8,
        ),
      );
      if (result == null || result.images.isEmpty) return null;
      return result.images.toList();
    } on CunningDocumentScannerException catch (e) {
      throw ScanFailedException(permissionDenied: e.code == 'permission_denied');
    } on Object {
      throw const ScanFailedException();
    }
  }
}

/// The document scanner. Override in tests.
@Riverpod(keepAlive: true)
DocumentScanner documentScanner(Ref ref) => const PluginDocumentScanner();
