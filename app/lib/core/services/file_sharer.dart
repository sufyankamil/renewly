import 'dart:io';
import 'dart:ui' show Rect;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'file_sharer.g.dart';

/// Hands a file to the system share sheet, where the user picks where it goes (Files, Mail,
/// Drive and so on). The app never sends it anywhere itself.
abstract interface class FileSharer {
  /// Opens the share sheet for [file]. [origin] is where it points from on iPad.
  Future<void> share(File file, {required String mimeType, Rect? origin});
}

/// [FileSharer] through `share_plus`.
class SystemFileSharer implements FileSharer {
  const new();

  @override
  Future<void> share(File file, {required String mimeType, Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        sharePositionOrigin: origin,
      ),
    );
  }
}

@Riverpod(keepAlive: true)
FileSharer fileSharer(Ref ref) => const SystemFileSharer();
