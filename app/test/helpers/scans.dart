import 'dart:async';

import 'package:renewly/core/services/document_scanner.dart';
import 'package:renewly/core/services/ocr_service.dart';
import 'package:renewly/features/items/domain/extraction.dart';
import 'package:renewly/features/items/domain/scan_store.dart';

/// Returns [pages] (null: the user cancelled) or throws [error], without a camera.
class FakeDocumentScanner implements DocumentScanner {
  new({this.pages, this.error});

  List<String>? pages;
  Exception? error;
  final sources = <ScanSource>[];

  @override
  Future<List<String>?> scan(ScanSource source) async {
    sources.add(source);
    final failure = error;
    if (failure != null) throw failure;
    return pages;
  }
}

/// Pages and text per document id, in memory. A moved page keeps its source path.
class InMemoryScanStore implements ScanStore {
  final byItem = <String, List<String>>{};
  final texts = <String, String>{};

  @override
  Future<void> saveText(String itemId, String text) async => texts[itemId] = text;

  @override
  Future<String?> text(String itemId) async => texts[itemId];

  @override
  Future<List<String>> addPages(String itemId, List<String> sourcePaths) async =>
      List.of((byItem[itemId] ??= [])..addAll(sourcePaths));

  @override
  Future<List<String>> pages(String itemId) async => List.of(byItem[itemId] ?? const []);

  @override
  Future<void> deletePages(String itemId) async {
    byItem.remove(itemId);
    texts.remove(itemId);
  }

  @override
  Future<void> deleteAllExcept(Set<String> keep) async {
    byItem.removeWhere((id, _) => !keep.contains(id));
    texts.removeWhere((id, _) => !keep.contains(id));
  }
}

/// Returns [text] for any pages, or throws [error], without ML Kit.
class FakeOcrService implements OcrService {
  new({this.text = '', this.error});

  String text;
  Exception? error;
  final calls = <List<String>>[];

  @override
  Future<String> readText(List<String> imagePaths) async {
    calls.add(imagePaths);
    final failure = error;
    if (failure != null) throw failure;
    return text;
  }
}

/// Answers AI reading with [reading], or throws [problem], without a server. Records what it
/// was sent.
class FakeExtractionService implements ExtractionService {
  new({this.reading = const AiReading(), this.problem});

  AiReading reading;
  ExtractionProblem? problem;
  final sent = <String>[];

  /// When set, extract waits for it, so a test can change the form meanwhile.
  Completer<void>? gate;

  @override
  Future<AiReading> extract(String redactedText) async {
    sent.add(redactedText);
    await gate?.future;
    final failure = problem;
    if (failure != null) throw ExtractionException(failure);
    return reading;
  }
}
