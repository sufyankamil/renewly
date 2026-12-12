import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:renewly/core/network/supabase_client.dart';
import 'package:renewly/features/items/domain/extraction.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_extraction_service.g.dart';

/// Calls the `extract-fields` Edge Function (`supabase/README.md`), which reads the text with
/// Gemini. The functions client sends the signed-in user's access token. Nothing sent or
/// returned is logged.
class SupabaseExtractionService implements ExtractionService {
  const new(this._client);

  final SupabaseClient _client;

  static const _timeout = Duration(seconds: 45);

  @override
  Future<AiReading> extract(String redactedText) async {
    if (_client.auth.currentSession == null) {
      throw const ExtractionException(ExtractionProblem.notSignedIn);
    }
    try {
      final response = await _client.functions
          .invoke('extract-fields', body: {'text': redactedText})
          .timeout(_timeout);
      return aiReadingFromJson(response.data);
    } on FunctionException catch (error) {
      throw ExtractionException(switch (error.status) {
        401 => ExtractionProblem.notSignedIn,
        429 => ExtractionProblem.limited,
        _ => ExtractionProblem.failed,
      });
    } on SocketException {
      throw const ExtractionException(ExtractionProblem.offline);
    } on http.ClientException {
      throw const ExtractionException(ExtractionProblem.offline);
    } on TimeoutException {
      throw const ExtractionException(ExtractionProblem.failed);
    } on FormatException {
      throw const ExtractionException(ExtractionProblem.failed);
    }
  }
}

/// Turns the function's reply into an [AiReading]. Each field is checked on its own: one
/// that is missing, malformed or carries a number is left out, and the others are kept.
AiReading aiReadingFromJson(Object? json) {
  if (json is! Map) throw const FormatException('Not an object');

  ScanGuess<T>? guess<T>(Object? raw, T? Function(Object? value) parse) {
    if (raw is! Map) return null;
    final confidence = raw['confidence'];
    if (confidence is! num || confidence < ScanReading.threshold || confidence > 1) return null;
    final value = parse(raw['value']);
    return value == null ? null : ScanGuess(value, confidence.toDouble());
  }

  DocumentKind? kind(Object? value) {
    for (final kind in DocumentKind.values) {
      if (kind.name == value) return kind;
    }
    return null;
  }

  String? name(Object? value) {
    if (value is! String) return null;
    final tidy = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (tidy.isEmpty || tidy.length > 60) return null;
    // The server already drops names with numbers. Check again: a name syncs.
    return ScanText.redact(tidy) == tidy ? tidy : null;
  }

  DateTime? date(Object? value) {
    if (value is! String) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final (year, month, day) = (int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
    final parsed = DateTime(year, month, day);
    return parsed.year == year && parsed.month == month && parsed.day == day ? parsed : null;
  }

  return AiReading(
    kind: guess(json['type'], kind),
    name: guess(json['name'], name),
    issuedOn: guess(json['issued'], date),
    expiresOn: guess(json['expires'], date),
  );
}

/// AI reading, or null when this build has no Supabase project. Override in tests.
@Riverpod(keepAlive: true)
ExtractionService? extractionService(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseExtractionService(client);
}
