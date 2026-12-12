import 'package:renewly/features/items/domain/scan_reading.dart';

/// What AI reading found in a scan's text (issue #64, ADR 0003). The server leaves out
/// anything below its confidence threshold, so every guess here is sure enough to fill in.
final class AiReading {
  const new({this.kind, this.name, this.issuedOn, this.expiresOn});

  final ScanGuess<DocumentKind>? kind;

  /// A short name for the document, such as "Samsung TV warranty". Never holds a number.
  final ScanGuess<String>? name;
  final ScanGuess<DateTime>? issuedOn;
  final ScanGuess<DateTime>? expiresOn;

  bool get isEmpty => kind == null && name == null && issuedOn == null && expiresOn == null;
}

/// Why AI reading didn't give an answer.
enum ExtractionProblem {
  /// No account, or the session ended.
  notSignedIn,

  /// No connection.
  offline,

  /// Today's readings for this account are used up.
  limited,

  /// The service failed or isn't set up.
  failed,
}

class ExtractionException implements Exception {
  const new(this.problem);

  final ExtractionProblem problem;

  @override
  String toString() => 'ExtractionException($problem)';
}

/// Reads a scan's redacted text with AI, on the server. Only ever called when the user asks
/// for it on a scan, and only with text that went through `ScanText.redact`. Images are never
/// sent.
abstract interface class ExtractionService {
  /// Throws [ExtractionException].
  Future<AiReading> extract(String redactedText);
}
