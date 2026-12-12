import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/items/data/supabase_extraction_service.dart';
import 'package:renewly/features/items/domain/scan_reading.dart';

void main() {
  Map<String, Object?> sure(Object? value, [double confidence = 0.9]) => {
    'value': value,
    'confidence': confidence,
  };

  test('reads every field the function returns', () {
    final reading = aiReadingFromJson({
      'type': sure('passport', 0.95),
      'name': sure('UAE  passport '),
      'issued': sure('2017-04-27'),
      'expires': sure('2027-04-26', 1),
    });

    expect(reading.kind?.value, DocumentKind.passport);
    expect(reading.kind?.confidence, 0.95);
    expect(reading.name?.value, 'UAE passport');
    expect(reading.issuedOn?.value, DateTime(2017, 4, 27));
    expect(reading.expiresOn?.value, DateTime(2027, 4, 26));
  });

  test('null fields and unsure ones are left out', () {
    final reading = aiReadingFromJson({
      'type': null,
      'name': sure('Passport', 0.4),
      'issued': sure(null),
      'expires': sure('2027-04-26', 1.5),
    });
    expect(reading.isEmpty, isTrue);
  });

  test('a malformed field is left out and the others are kept', () {
    final reading = aiReadingFromJson({
      'type': sure('bank_statement'),
      'name': sure(42),
      'issued': sure('2027-02-29'),
      'expires': sure('2028-02-29'),
    });
    expect(reading.kind, isNull);
    expect(reading.name, isNull);
    expect(reading.issuedOn, isNull);
    expect(reading.expiresOn?.value, DateTime(2028, 2, 29));
  });

  test('a name with a document or card number is dropped', () {
    for (final name in ['Passport N1234567', 'Card 4111 1111 1111 1111', 'x' * 61]) {
      expect(aiReadingFromJson({'name': sure(name)}).name, isNull, reason: name);
    }
    expect(
      aiReadingFromJson({'name': sure('iPhone 15 warranty')}).name?.value,
      'iPhone 15 warranty',
    );
  });

  test('a reply that is not an object is a format error', () {
    expect(() => aiReadingFromJson('nope'), throwsFormatException);
    expect(() => aiReadingFromJson(null), throwsFormatException);
  });
}
