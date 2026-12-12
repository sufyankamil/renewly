import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// One scanned page from this device's storage. Shows a placeholder if the file can't be read.
class ScanPageImage extends StatelessWidget {
  const new({required this.path, this.fit = BoxFit.cover, this.decodeWidth, super.key});

  final String path;
  final BoxFit fit;

  /// Decodes at about this many logical pixels wide, so thumbnails don't hold full-size
  /// images in memory. Null decodes at full size.
  final double? decodeWidth;

  @override
  Widget build(BuildContext context) {
    final width = decodeWidth;
    return Image.file(
      File(path),
      fit: fit,
      cacheWidth: width == null ? null : (width * MediaQuery.devicePixelRatioOf(context)).round(),
      // The label comes from the caller, which knows the page number.
      excludeFromSemantics: true,
      errorBuilder: (context, _, _) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            semanticLabel: AppLocalizations.of(context).scanPageMissing,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ),
    );
  }
}
