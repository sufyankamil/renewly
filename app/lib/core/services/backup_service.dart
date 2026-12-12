import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_service.g.dart';

/// Why a backup or restore didn't happen. The UI turns each into a sentence; no details are
/// logged (AGENTS.md §6).
enum BackupProblem {
  /// Backup needs a Renewly account (AGENTS.md §1).
  notSignedIn,

  /// iCloud Drive is off or the phone isn't signed in to iCloud.
  cloudUnavailable,

  /// The user didn't allow Renewly to use its Google Drive folder.
  notAuthorized,

  /// No connection.
  offline,

  /// There is no backup to restore.
  noBackup,

  /// The backup is damaged or isn't a Renewly backup.
  unreadable,

  /// The backup was made by a newer version of Renewly.
  tooNew,

  /// Anything else.
  failed,
}

final class BackupException implements Exception {
  const new(this.problem);

  final BackupProblem problem;

  @override
  String toString() => 'BackupException(${problem.name})';
}

/// The backup kept in the user's cloud.
final class RemoteBackup {
  const new({required this.modifiedAt, this.sizeBytes});

  final DateTime modifiedAt;
  final int? sizeBytes;
}

/// Keeps one backup file in the user's *own* cloud (`docs/architecture.md` §6): iCloud Drive
/// on iOS, the app's hidden folder in Google Drive on Android. Nothing goes to our servers.
/// Every method throws [BackupException].
abstract interface class BackupService {
  /// The backup in the cloud, or null if there is none yet.
  Future<RemoteBackup?> latest();

  /// Replaces the backup in the cloud with [archive].
  Future<void> upload(File archive);

  /// Downloads the backup into [destination]. Throws [BackupProblem.noBackup] if there is
  /// none.
  Future<void> download(File destination);
}

/// The backup's file name in the cloud.
const backupFileName = 'renewly-backup.zip';

/// iCloud Drive, through the app's ubiquity container (`ios/Runner/AppDelegate.swift`). The
/// file sits outside the container's Documents folder, so it isn't listed in the Files app.
class ICloudBackupService implements BackupService {
  const new();

  static const _channel = MethodChannel('renewly/backup');

  @override
  Future<RemoteBackup?> latest() => _call(() async {
    final info = await _channel.invokeMapMethod<String, Object?>('info');
    if (info == null) return null;
    return RemoteBackup(
      modifiedAt: DateTime.fromMillisecondsSinceEpoch(info['modifiedAt']! as int, isUtc: true),
      sizeBytes: info['size'] as int?,
    );
  });

  @override
  Future<void> upload(File archive) =>
      _call(() => _channel.invokeMethod<void>('upload', {'path': archive.path}));

  @override
  Future<void> download(File destination) =>
      _call(() => _channel.invokeMethod<void>('download', {'path': destination.path}));

  static Future<T> _call<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (error) {
      throw BackupException(switch (error.code) {
        'unavailable' => BackupProblem.cloudUnavailable,
        'not_found' => BackupProblem.noBackup,
        _ => BackupProblem.failed,
      });
    } on MissingPluginException {
      throw const BackupException(BackupProblem.cloudUnavailable);
    }
  }
}

/// Asks Google for a Drive access token limited to the app's hidden folder (`drive.appdata`).
/// The first time, Android shows the consent screen.
typedef DriveTokenSource = Future<String> Function();

/// The `appDataFolder` of the user's Google Drive, through the Drive REST API: a folder only
/// Renewly can see, which counts against the user's own Drive storage.
class GoogleDriveBackupService implements BackupService {
  new(this._client, this._token);

  final http.Client _client;
  final DriveTokenSource _token;

  static const _api = 'https://www.googleapis.com/drive/v3/files';
  static const _upload = 'https://www.googleapis.com/upload/drive/v3/files';

  @override
  Future<RemoteBackup?> latest() => _guard(() async {
    final file = await _find(await _authorize());
    if (file == null) return null;
    return RemoteBackup(
      modifiedAt: DateTime.parse(file['modifiedTime']! as String).toUtc(),
      sizeBytes: int.tryParse('${file['size']}'),
    );
  });

  @override
  Future<void> upload(File archive) => _guard(() async {
    final token = await _authorize();
    final existing = await _find(token);
    final length = await archive.length();
    // Resumable upload: one request for the metadata, then the bytes streamed from disk, so
    // a backup with many scans isn't read into memory.
    final start =
        http.Request(
            existing == null ? 'POST' : 'PATCH',
            Uri.parse(
              existing == null
                  ? '$_upload?uploadType=resumable'
                  : '$_upload/${existing['id']}?uploadType=resumable',
            ),
          )
          ..headers.addAll({
            ..._auth(token),
            'Content-Type': 'application/json; charset=UTF-8',
            'X-Upload-Content-Type': 'application/zip',
            'X-Upload-Content-Length': '$length',
          })
          ..body = jsonEncode({
            'name': backupFileName,
            if (existing == null) 'parents': ['appDataFolder'],
          });
    final started = await _send(start);
    final location = started.headers['location'];
    if (location == null) throw const BackupException(BackupProblem.failed);

    final put = http.StreamedRequest('PUT', Uri.parse(location))
      ..headers.addAll({'Content-Type': 'application/zip', 'Content-Length': '$length'})
      ..contentLength = length;
    unawaited(archive.openRead().pipe(put.sink));
    await _send(put);
  });

  @override
  Future<void> download(File destination) => _guard(() async {
    final token = await _authorize();
    final file = await _find(token);
    if (file == null) throw const BackupException(BackupProblem.noBackup);
    final request = http.Request('GET', Uri.parse('$_api/${file['id']}?alt=media'))
      ..headers.addAll(_auth(token));
    final response = await _client.send(request);
    if (response.statusCode != 200) {
      await response.stream.drain<void>();
      throw BackupException(_problemFor(response.statusCode));
    }
    await response.stream.pipe(destination.openWrite());
  });

  Future<Map<String, Object?>?> _find(String token) async {
    final uri = Uri.parse(_api).replace(
      queryParameters: {
        'spaces': 'appDataFolder',
        'q': "name = '$backupFileName' and trashed = false",
        'fields': 'files(id,modifiedTime,size)',
        'orderBy': 'modifiedTime desc',
        'pageSize': '1',
      },
    );
    final response = await _send(http.Request('GET', uri)..headers.addAll(_auth(token)));
    final body = jsonDecode(await response.stream.bytesToString()) as Map<String, Object?>;
    final files = (body['files'] as List<Object?>? ?? const []).cast<Map<String, Object?>>();
    return files.isEmpty ? null : files.first;
  }

  Future<String> _authorize() async {
    try {
      return await _token();
    } on PlatformException catch (error) {
      throw BackupException(
        error.code == 'denied' ? BackupProblem.notAuthorized : BackupProblem.failed,
      );
    } on MissingPluginException {
      throw const BackupException(BackupProblem.cloudUnavailable);
    }
  }

  Future<http.StreamedResponse> _send(http.BaseRequest request) async {
    final response = await _client.send(request);
    if (response.statusCode >= 200 && response.statusCode < 300) return response;
    await response.stream.drain<void>();
    throw BackupException(_problemFor(response.statusCode));
  }

  static Map<String, String> _auth(String token) => {'Authorization': 'Bearer $token'};

  static BackupProblem _problemFor(int status) => switch (status) {
    401 || 403 => BackupProblem.notAuthorized,
    404 => BackupProblem.noBackup,
    _ => BackupProblem.failed,
  };

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on BackupException {
      rethrow;
    } on SocketException {
      throw const BackupException(BackupProblem.offline);
    } on http.ClientException {
      throw const BackupException(BackupProblem.offline);
    } on FormatException {
      throw const BackupException(BackupProblem.failed);
    }
  }
}

/// The Drive token, from `MainActivity.kt` (Google Identity's AuthorizationClient).
Future<String> platformDriveToken() async {
  const channel = MethodChannel('renewly/google_drive');
  final token = await channel.invokeMethod<String>('accessToken');
  if (token == null || token.isEmpty) {
    throw PlatformException(code: 'denied');
  }
  return token;
}

/// Where backups go on this platform, or null where there is none (desktop, web).
@Riverpod(keepAlive: true)
BackupService? backupService(Ref ref) {
  if (Platform.isIOS) return const ICloudBackupService();
  if (Platform.isAndroid) {
    final client = http.Client();
    ref.onDispose(client.close);
    return GoogleDriveBackupService(client, platformDriveToken);
  }
  return null;
}
