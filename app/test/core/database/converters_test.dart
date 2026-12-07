import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/converters.dart';
import 'package:renewly/features/subscriptions/domain/subscription.dart';

void main() {
  group('DateOnlyConverter', () {
    const converter = DateOnlyConverter();

    test('stores dates as YYYY-MM-DD without time', () {
      expect(converter.toSql(DateTime(2027, 4, 26, 23, 59)), '2027-04-26');
      expect(converter.toSql(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('round-trips to a local calendar date', () {
      expect(converter.fromSql('2027-04-26'), DateTime(2027, 4, 26));
    });
  });

  test('IntListConverter round-trips reminder offsets', () {
    const converter = IntListConverter();
    expect(converter.toSql([60, 30, 7]), '[60,30,7]');
    expect(converter.fromSql('[60,30,7]'), [60, 30, 7]);
  });

  group('WireEnumConverter', () {
    const converter = WireEnumConverter<SubscribedVia>(SubscribedVia.values);

    test('stores the Supabase value, not the Dart name', () {
      expect(converter.toSql(SubscribedVia.appStore), 'app_store');
      expect(converter.fromSql('play_store'), SubscribedVia.playStore);
    });

    test('rejects unknown values', () {
      expect(() => converter.fromSql('carrier_billing'), throwsArgumentError);
    });
  });
}
