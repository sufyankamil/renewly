import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:renewly/core/services/backup_service.dart';

void main() {
  late Directory temp;
  late List<http.Request> requests;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('drive_test');
    requests = [];
  });

  tearDown(() => temp.delete(recursive: true));

  Matcher problem(BackupProblem problem) =>
      throwsA(isA<BackupException>().having((e) => e.problem, 'problem', problem));

  /// A Drive that has [files] in the app folder and answers uploads.
  GoogleDriveBackupService drive({
    List<Map<String, Object?>> files = const [],
    int status = 200,
    List<int> content = const [],
    Future<String> Function()? token,
  }) {
    final client = MockClient((request) async {
      requests.add(request);
      if (status != 200) return http.Response('', status);
      final path = request.url.path;
      if (request.method == 'GET' && request.url.queryParameters['alt'] == 'media') {
        return http.Response.bytes(content, 200);
      }
      if (request.method == 'GET') return http.Response(jsonEncode({'files': files}), 200);
      if (path.startsWith('/upload/') && request.method != 'PUT') {
        return http.Response('', 200, headers: {'location': 'https://upload.example/session'});
      }
      return http.Response('{}', 200);
    });
    return GoogleDriveBackupService(client, token ?? () async => 'token');
  }

  test('finds the backup in the app folder', () async {
    final service = drive(
      files: [
        {'id': 'f1', 'modifiedTime': '2026-12-06T08:12:00Z', 'size': '2048'},
      ],
    );

    final backup = await service.latest();

    expect(backup?.modifiedAt, DateTime.utc(2026, 12, 6, 8, 12));
    expect(backup?.sizeBytes, 2048);
    final query = requests.single.url.queryParameters;
    expect(query['spaces'], 'appDataFolder');
    expect(requests.single.headers['Authorization'], 'Bearer token');
  });

  test('no backup yet', () async {
    expect(await drive().latest(), isNull);
    await expectLater(
      drive().download(File('${temp.path}/x.zip')),
      problem(BackupProblem.noBackup),
    );
  });

  test('the first upload creates the file in the app folder', () async {
    final archive = File('${temp.path}/backup.zip')..writeAsBytesSync([1, 2, 3, 4]);

    await drive().upload(archive);

    final start = requests[1];
    expect(start.method, 'POST');
    expect(start.url.queryParameters['uploadType'], 'resumable');
    expect(jsonDecode(start.body), {
      'name': backupFileName,
      'parents': ['appDataFolder'],
    });
    expect(start.headers['X-Upload-Content-Length'], '4');
    final put = requests[2];
    expect(put.method, 'PUT');
    expect(put.url.toString(), 'https://upload.example/session');
    expect(put.bodyBytes, [1, 2, 3, 4]);
  });

  test('later uploads replace the same file', () async {
    final archive = File('${temp.path}/backup.zip')..writeAsBytesSync([5]);

    await drive(
      files: [
        {'id': 'f1', 'modifiedTime': '2026-12-06T08:12:00Z'},
      ],
    ).upload(archive);

    expect(requests[1].method, 'PATCH');
    expect(requests[1].url.path, endsWith('/files/f1'));
    expect(jsonDecode(requests[1].body), {'name': backupFileName});
  });

  test('downloads the backup', () async {
    final destination = File('${temp.path}/download.zip');

    await drive(
      files: [
        {'id': 'f1', 'modifiedTime': '2026-12-06T08:12:00Z'},
      ],
      content: [9, 8, 7],
    ).download(destination);

    expect(destination.readAsBytesSync(), [9, 8, 7]);
  });

  test('turns failures into problems', () async {
    await expectLater(drive(status: 401).latest(), problem(BackupProblem.notAuthorized));
    await expectLater(drive(status: 500).latest(), problem(BackupProblem.failed));
    await expectLater(
      drive(token: () async => throw PlatformException(code: 'denied')).latest(),
      problem(BackupProblem.notAuthorized),
    );
    final offline = GoogleDriveBackupService(
      MockClient((_) async => throw const SocketException('offline')),
      () async => 'token',
    );
    await expectLater(offline.latest(), problem(BackupProblem.offline));
  });
}
