import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:renewly/features/export/domain/export_csv.dart';
import 'package:renewly/features/items/data/drift_item_repository.dart';
import 'package:renewly/features/items/domain/item_repository.dart';
import 'package:renewly/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:renewly/features/subscriptions/domain/subscription_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_exporter.g.dart';

/// Writes documents and subscriptions to `renewly-export-YYYY-MM-DD.zip`: one CSV per kind
/// (issue #74). No scans and no scan text go in.
class DataExporter {
  new({required this.items, required this.subscriptions, required this.work});

  final ItemRepository items;
  final SubscriptionRepository subscriptions;

  /// Scratch space; the zip is written to an `export` folder in it.
  final Future<Directory> Function() work;

  /// Writes the export for [today] and returns the zip file. Replaces an earlier export of
  /// the same day.
  Future<File> export({required DateTime today}) async {
    final documents = await items.all();
    final subs = await subscriptions.watchAll().first;

    final archive = Archive()
      ..addFile(_csv(ExportCsv.itemsFileName, ExportCsv.items(documents)))
      ..addFile(_csv(ExportCsv.subscriptionsFileName, ExportCsv.subscriptions(subs)));

    final folder = Directory('${(await work()).path}${Platform.pathSeparator}export');
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    folder.createSync(recursive: true);
    final file = File('${folder.path}${Platform.pathSeparator}${fileName(today)}');
    await file.writeAsBytes(ZipEncoder().encodeBytes(archive), flush: true);
    return file;
  }

  /// `renewly-export-2026-12-12.zip`.
  static String fileName(DateTime today) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'renewly-export-${today.year}-${two(today.month)}-${two(today.day)}.zip';
  }

  static ArchiveFile _csv(String name, String text) {
    final bytes = utf8.encode(text);
    return ArchiveFile(name, bytes.length, bytes);
  }
}

@riverpod
DataExporter dataExporter(Ref ref) => DataExporter(
  items: ref.watch(itemRepositoryProvider),
  subscriptions: ref.watch(subscriptionRepositoryProvider),
  work: getTemporaryDirectory,
);
