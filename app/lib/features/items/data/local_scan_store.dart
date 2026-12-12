import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:renewly/features/items/domain/scan_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'local_scan_store.g.dart';

/// Keeps page images in `<app documents>/scans/<item id>/page-001.jpg`, `page-002.jpg`, ...
/// and the text read from them in `text.txt` beside them.
///
/// The app's documents folder is private to the app and is what a backup copies
/// (`docs/architecture.md` §6). Paths are worked out from the root every time, because iOS
/// moves the app's container when the app updates.
class LocalScanStore implements ScanStore {
  /// The root is the folder that holds one folder per document.
  new(this._root);

  final Future<Directory> Function() _root;

  // Ids are UUIDs. Anything else could reach outside the scans folder.
  static final _validId = RegExp(r'^[A-Za-z0-9-]+$');
  static final _pageName = RegExp(r'^page-(\d+)\.[A-Za-z0-9]+$');

  Future<Directory> _folder(String itemId) async {
    if (!_validId.hasMatch(itemId)) throw ArgumentError.value(itemId, 'itemId');
    final root = await _root();
    return Directory('${root.path}${Platform.pathSeparator}$itemId');
  }

  @override
  Future<List<String>> addPages(String itemId, List<String> sourcePaths) async {
    final folder = await _folder(itemId);
    await folder.create(recursive: true);
    // After the highest page number, so a gap left by a lost file never overwrites a page.
    final existing = await _numberedPages(folder);
    var next = existing.isEmpty ? 1 : existing.last.$1 + 1;
    for (final source in sourcePaths) {
      final extension = _extension(source);
      final name = 'page-${next.toString().padLeft(3, '0')}.$extension';
      await _move(File(source), '${folder.path}${Platform.pathSeparator}$name');
      next++;
    }
    return await pages(itemId);
  }

  @override
  Future<List<String>> pages(String itemId) async {
    final files = await _pageFiles(await _folder(itemId));
    return [for (final file in files) file.path];
  }

  static const _textFile = 'text.txt';

  @override
  Future<void> saveText(String itemId, String text) async {
    final folder = await _folder(itemId);
    await folder.create(recursive: true);
    await File('${folder.path}${Platform.pathSeparator}$_textFile').writeAsString(text);
  }

  @override
  Future<String?> text(String itemId) async {
    final file = File('${(await _folder(itemId)).path}${Platform.pathSeparator}$_textFile');
    return file.existsSync() ? await file.readAsString() : null;
  }

  @override
  Future<void> deletePages(String itemId) async {
    final folder = await _folder(itemId);
    if (folder.existsSync()) await folder.delete(recursive: true);
  }

  @override
  Future<void> deleteAllExcept(Set<String> keep) async {
    final root = await _root();
    if (!root.existsSync()) return;
    await for (final entry in root.list(followLinks: false)) {
      final name = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (!keep.contains(name)) await entry.delete(recursive: true);
    }
  }

  /// Page files in page order. Anything else in the folder is ignored.
  static Future<List<File>> _pageFiles(Directory folder) async => [
    for (final (_, file) in await _numberedPages(folder)) file,
  ];

  static Future<List<(int, File)>> _numberedPages(Directory folder) async {
    if (!folder.existsSync()) return const [];
    final numbered = <(int, File)>[];
    await for (final entry in folder.list(followLinks: false)) {
      if (entry is! File) continue;
      final match = _pageName.firstMatch(entry.uri.pathSegments.last);
      if (match != null) numbered.add((int.parse(match.group(1)!), entry));
    }
    numbered.sort((a, b) => a.$1.compareTo(b.$1));
    return numbered;
  }

  static String _extension(String path) {
    final name = path.split(Platform.pathSeparator).last;
    final dot = name.lastIndexOf('.');
    final extension = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
    return RegExp(r'^[a-z0-9]{1,5}$').hasMatch(extension) ? extension : 'jpg';
  }

  /// Renames when it can. The scanner may write to another volume (Android's external
  /// pictures folder), where a rename fails, so it falls back to copy and delete.
  static Future<void> _move(File source, String target) async {
    try {
      await source.rename(target);
    } on FileSystemException {
      await source.copy(target);
      await source.delete();
    }
  }
}

/// Where scans live on this device. Override in tests.
@Riverpod(keepAlive: true)
ScanStore scanStore(Ref ref) => LocalScanStore(() async {
  final documents = await getApplicationDocumentsDirectory();
  return Directory('${documents.path}${Platform.pathSeparator}scans');
});
