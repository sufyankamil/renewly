import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/items/data/local_scan_store.dart';

void main() {
  late Directory temp;
  late Directory root;
  late Directory scanner;
  late LocalScanStore store;

  const passport = '0193f0a0-0000-7000-8000-000000000001';
  const receipt = '0193f0a0-0000-7000-8000-000000000002';

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('scans_test');
    root = Directory('${temp.path}/scans');
    scanner = await Directory('${temp.path}/scanner-cache').create();
    store = LocalScanStore(() async => root);
  });

  tearDown(() => temp.delete(recursive: true));

  /// A file the scanner wrote, like `DOCUMENT_SCAN_1.jpg`.
  Future<String> scanned(String name, [String content = 'image']) async {
    final file = File('${scanner.path}/$name');
    await file.writeAsString(content);
    return file.path;
  }

  String name(String path) => path.split(Platform.pathSeparator).last;

  test('moves scanned pages into the document folder, numbered in order', () async {
    final first = await scanned('DOCUMENT_SCAN_1.JPG', 'front');
    final second = await scanned('DOCUMENT_SCAN_2.png', 'back');

    final pages = await store.addPages(passport, [first, second]);

    expect(pages.map(name), ['page-001.jpg', 'page-002.png']);
    expect(pages.first, startsWith('${root.path}/$passport/'));
    expect(await File(pages.first).readAsString(), 'front');
    expect(File(first).existsSync(), isFalse, reason: "the scanner's copy is moved, not kept");
    expect(await store.pages(passport), pages);
  });

  test('more pages go after the existing ones, even past a gap', () async {
    await store.addPages(passport, [await scanned('a.jpg'), await scanned('b.jpg')]);
    await File('${root.path}/$passport/page-001.jpg').delete();

    final pages = await store.addPages(passport, [await scanned('c.jpg')]);

    expect(pages.map(name), ['page-002.jpg', 'page-003.jpg']);
  });

  test('orders pages by number, not by name, and ignores other files', () async {
    final folder = await Directory('${root.path}/$passport').create(recursive: true);
    for (final file in ['page-010.jpg', 'page-002.jpg', 'notes.txt', 'page-x.jpg']) {
      await File('${folder.path}/$file').writeAsString('');
    }

    expect((await store.pages(passport)).map(name), ['page-002.jpg', 'page-010.jpg']);
  });

  test('a document without a scan has no pages', () async {
    expect(await store.pages(passport), isEmpty);
    await store.deletePages(passport);
  });

  test('deletes one document', () async {
    await store.addPages(passport, [await scanned('a.jpg')]);
    await store.addPages(receipt, [await scanned('b.jpg')]);

    await store.deletePages(passport);

    expect(await store.pages(passport), isEmpty);
    expect(await store.pages(receipt), hasLength(1));
  });

  test('deletes every document that is not kept', () async {
    await store.addPages(passport, [await scanned('a.jpg')]);
    await store.addPages(receipt, [await scanned('b.jpg')]);

    await store.deleteAllExcept({receipt});

    expect(Directory('${root.path}/$passport').existsSync(), isFalse);
    expect(await store.pages(receipt), hasLength(1));

    await store.deleteAllExcept({});
    expect(root.listSync(), isEmpty);
  });

  test('clearing before any scan does nothing', () async {
    await store.deleteAllExcept({});
    expect(root.existsSync(), isFalse);
  });

  test('refuses an id that could reach outside the scans folder', () async {
    expect(() => store.pages('../secrets'), throwsArgumentError);
    expect(() => store.deletePages(''), throwsArgumentError);
  });
}
