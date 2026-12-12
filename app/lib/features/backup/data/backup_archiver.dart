import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/backup_service.dart';
import 'package:renewly/features/backup/domain/backup_manifest.dart';

/// Writes this device's data and scans to one backup file, and restores from one
/// (`docs/architecture.md` §6, issue #65).
///
/// Rows are copied as stored, column by column, so the file needs no mapping code per table.
/// Restoring keeps only the columns this version knows; columns added since the backup was
/// made take their defaults.
class BackupArchiver {
  new(this._db, this._scansRoot);

  final AppDatabase _db;
  final Future<Directory> Function() _scansRoot;

  /// Parents before children, the order rows are inserted in.
  static const tables = ['people', 'items', 'subscriptions', 'user_settings'];

  static const _manifestName = 'manifest.json';
  static const _dataName = 'data.json';
  static const _scansPrefix = 'scans/';

  /// A scan file inside the backup: `scans/<item id>/page-001.jpg` or `.../text.txt`. Nothing
  /// else is extracted, so a crafted file can't write outside the scans folder.
  static final _scanEntry = RegExp(r'^scans/([A-Za-z0-9-]+)/(page-\d+\.[A-Za-z0-9]+|text\.txt)$');
  static final _pageName = RegExp(r'^page-\d+\.[A-Za-z0-9]+$');

  /// Writes the backup to [destination] and returns its manifest.
  Future<BackupManifest> write(
    File destination, {
    required DateTime now,
    String? appVersion,
  }) async {
    // One read transaction, so the tables agree with each other.
    final data = await _db.transaction(() async {
      return {
        for (final table in tables)
          table: [for (final row in await _db.customSelect(_ownRows(table)).get()) row.data],
      };
    });

    final root = await _scansRoot();
    final scanFiles = <(File, String)>[];
    if (root.existsSync()) {
      await for (final entity in root.list(recursive: true)) {
        if (entity is! File) continue;
        final name = '$_scansPrefix${_relative(root, entity)}';
        if (_scanEntry.hasMatch(name)) scanFiles.add((entity, name));
      }
    }

    int live(String table) => data[table]!.where((row) => row['deleted_at'] == null).length;
    final manifest = BackupManifest(
      format: BackupManifest.currentFormat,
      schemaVersion: _db.schemaVersion,
      createdAt: now,
      items: live('items'),
      subscriptions: live('subscriptions'),
      pages: scanFiles.where((f) => _pageName.hasMatch(f.$1.uri.pathSegments.last)).length,
      appVersion: appVersion,
    );

    final encoder = ZipFileEncoder()..create(destination.path);
    try {
      encoder
        ..addArchiveFile(ArchiveFile.string(_manifestName, jsonEncode(manifest.toJson())))
        ..addArchiveFile(ArchiveFile.string(_dataName, jsonEncode(data)));
      for (final (file, name) in scanFiles) {
        // Already compressed images: store them as they are.
        await encoder.addFile(file, name, 0);
      }
    } finally {
      await encoder.close();
    }
    return manifest;
  }

  /// Reads only the manifest of the backup in [source]. Throws [BackupException].
  Future<BackupManifest> readManifest(File source) async {
    final input = InputFileStream(source.path);
    try {
      return _manifest(_decode(input));
    } finally {
      await input.close();
    }
  }

  /// Replaces this device's data and scans with the backup in [source], and returns its
  /// manifest. Throws [BackupException]; nothing changes on the device unless it succeeds.
  ///
  /// Restored rows are marked to sync, so the server gets anything it is missing. It keeps
  /// whichever copy of a row is newer (`keep_newer_rows`).
  Future<BackupManifest> restore(File source) async {
    final input = InputFileStream(source.path);
    final root = await _scansRoot();
    final staging = Directory('${root.path}.restoring');
    try {
      final archive = _decode(input);
      final manifest = _manifest(archive);
      final data = _data(archive);

      // Scans first, into a folder beside the real one.
      if (staging.existsSync()) await staging.delete(recursive: true);
      for (final entry in archive.files) {
        if (!entry.isFile || !_scanEntry.hasMatch(entry.name)) continue;
        final file = File(
          [
            staging.path,
            ...entry.name.substring(_scansPrefix.length).split('/'),
          ].join(Platform.pathSeparator),
        );
        await file.parent.create(recursive: true);
        final output = OutputFileStream(file.path);
        try {
          entry.writeContent(output);
        } finally {
          await output.close();
        }
      }

      await _replaceRows(data);

      // The rows are in: swap the scans folder.
      final old = Directory('${root.path}.old');
      if (old.existsSync()) await old.delete(recursive: true);
      if (root.existsSync()) await root.rename(old.path);
      if (staging.existsSync()) {
        await staging.rename(root.path);
      } else {
        await root.create(recursive: true);
      }
      if (old.existsSync()) await old.delete(recursive: true);
      return manifest;
    } on BackupException {
      rethrow;
    } on FormatException {
      // Also ArchiveException: a damaged zip.
      throw const BackupException(BackupProblem.unreadable);
    } finally {
      await input.close();
      if (staging.existsSync()) await staging.delete(recursive: true);
    }
  }

  Archive _decode(InputFileStream input) {
    try {
      return ZipDecoder().decodeStream(input);
    } on Object {
      throw const BackupException(BackupProblem.unreadable);
    }
  }

  BackupManifest _manifest(Archive archive) {
    final entry = archive.find(_manifestName);
    if (entry == null) throw const BackupException(BackupProblem.unreadable);
    final BackupManifest manifest;
    try {
      manifest = BackupManifest.fromJson(jsonDecode(utf8.decode(entry.content)));
    } on FormatException {
      throw const BackupException(BackupProblem.unreadable);
    }
    if (manifest.format > BackupManifest.currentFormat ||
        manifest.schemaVersion > _db.schemaVersion) {
      throw const BackupException(BackupProblem.tooNew);
    }
    return manifest;
  }

  Map<String, List<Map<String, Object?>>> _data(Archive archive) {
    final entry = archive.find(_dataName);
    if (entry == null) throw const BackupException(BackupProblem.unreadable);
    final json = jsonDecode(utf8.decode(entry.content));
    if (json is! Map<String, Object?>) throw const FormatException('Bad data');
    return {
      for (final table in tables)
        table: [
          for (final row in json[table] as List<Object?>? ?? const [])
            if (row is Map<String, Object?>) row else throw const FormatException('Bad row'),
        ],
    };
  }

  Future<void> _replaceRows(Map<String, List<Map<String, Object?>>> data) {
    return _db.transaction(() async {
      for (final table in tables.reversed) {
        await _db.customStatement('DELETE FROM $table');
      }
      for (final table in tables) {
        final known = {
          for (final column in await _db.customSelect('PRAGMA table_info($table)').get())
            column.read<String>('name'),
        };
        for (final row in data[table]!) {
          // Only columns this version has, by name from the schema, never from the file.
          final values = {
            for (final MapEntry(:key, :value) in row.entries)
              if (known.contains(key) && key != 'sync_state') key: value,
            'sync_state': 'pending',
          };
          for (final value in values.values) {
            if (value != null && value is! String && value is! num && value is! bool) {
              throw const FormatException('Bad value');
            }
          }
          final columns = values.keys.toList();
          await _db.customInsert(
            'INSERT INTO $table (${columns.join(', ')}) '
            'VALUES (${List.filled(columns.length, '?').join(', ')})',
            variables: [for (final column in columns) Variable<Object>(values[column])],
          );
        }
      }
    });
  }

  /// Backups hold only the user's own rows: what other family members shared is in their
  /// accounts (ADR 0004). user_settings has no owner column.
  static String _ownRows(String table) => table == 'user_settings'
      ? 'SELECT * FROM $table'
      : 'SELECT * FROM $table WHERE owner_id IS NULL';

  static String _relative(Directory root, File file) {
    final base = root.absolute.uri.pathSegments.where((s) => s.isNotEmpty).length;
    return file.absolute.uri.pathSegments.skip(base).join('/');
  }
}
