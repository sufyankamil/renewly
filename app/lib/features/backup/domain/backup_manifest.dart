/// What a backup holds, written as `manifest.json` at the root of the backup file (issue #65).
///
/// The file is a zip:
///
/// - `manifest.json`: this.
/// - `data.json`: every row of the synced tables, as stored on the device.
/// - `scans/<item id>/page-001.jpg`, ..., `text.txt`: the scanned pages (§4).
final class BackupManifest {
  const new({
    required this.format,
    required this.schemaVersion,
    required this.createdAt,
    required this.items,
    required this.subscriptions,
    required this.pages,
    this.appVersion,
  });

  /// Throws [FormatException] if [json] isn't a manifest.
  factory fromJson(Object? json) {
    if (json is! Map<String, Object?>) throw const FormatException('Not a backup manifest');
    int count(String key) => switch (json[key]) {
      final int value when value >= 0 => value,
      _ => throw FormatException('Bad $key'),
    };
    final createdAt = DateTime.tryParse('${json['createdAt']}');
    if (createdAt == null) throw const FormatException('Bad createdAt');
    return BackupManifest(
      format: count('format'),
      schemaVersion: count('schemaVersion'),
      createdAt: createdAt.toUtc(),
      items: count('items'),
      subscriptions: count('subscriptions'),
      pages: count('pages'),
      appVersion: json['appVersion'] as String?,
    );
  }

  /// Bumped when the file's layout changes; a newer one can't be read.
  static const currentFormat = 1;

  final int format;

  /// The database schema the rows come from. A newer one can't be read.
  final int schemaVersion;

  final DateTime createdAt;

  /// Counts, shown before restoring.
  final int items;
  final int subscriptions;
  final int pages;

  final String? appVersion;

  Map<String, Object?> toJson() => {
    'format': format,
    'schemaVersion': schemaVersion,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'items': items,
    'subscriptions': subscriptions,
    'pages': pages,
    if (appVersion != null) 'appVersion': appVersion,
  };
}
