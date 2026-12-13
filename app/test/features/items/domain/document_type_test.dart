import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/items/domain/item.dart';

void main() {
  group('catalogue', () {
    test('every key is unique, stable-looking and fits the column', () {
      final keys = DocumentType.values.map((t) => t.wire).toList();
      expect(keys.toSet(), hasLength(keys.length));
      for (final key in keys) {
        expect(key, matches(RegExp(r'^([a-z]{2}\.)?[a-z0-9_]+$')), reason: key);
        expect(key.length, inInclusiveRange(1, 60), reason: key);
      }
    });

    test('a country-specific key starts with its country code', () {
      for (final type in DocumentType.values) {
        final country = type.country;
        if (country == null) {
          expect(type.wire, isNot(contains('.')), reason: type.wire);
        } else {
          expect(type.wire, startsWith('${country.wire.toLowerCase()}.'), reason: type.wire);
        }
      }
    });

    test('lead times are plausible and fit the reminder limits', () {
      for (final type in DocumentType.values) {
        expect(type.leadTimeDays, inInclusiveRange(1, 365), reason: type.wire);
      }
    });

    test('every type has a checklist without repeats', () {
      for (final type in DocumentType.values) {
        expect(type.checklist, isNotEmpty, reason: type.wire);
        expect(type.checklist.toSet(), hasLength(type.checklist.length), reason: type.wire);
      }
    });

    test('dependencies point at other types, without cycles', () {
      bool reaches(DocumentType from, DocumentType target, Set<DocumentType> seen) {
        for (final dependency in from.requires) {
          if (dependency.type == target) return true;
          if (seen.add(dependency.type) && reaches(dependency.type, target, seen)) return true;
        }
        return false;
      }

      for (final type in DocumentType.values) {
        for (final dependency in type.requires) {
          expect(dependency.type, isNot(type), reason: type.wire);
          expect(dependency.minValidDays, greaterThanOrEqualTo(0), reason: type.wire);
        }
        expect(reaches(type, type, {}), isFalse, reason: '${type.wire} depends on itself');
      }
    });

    test('car registration needs car insurance', () {
      expect(DocumentType.carRegistration.requires.map((d) => d.type), [DocumentType.carInsurance]);
    });
  });

  group('fromWire', () {
    test('finds a known key', () {
      expect(DocumentType.fromWire('passport'), DocumentType.passport);
      expect(DocumentType.fromWire('car_registration'), DocumentType.carRegistration);
    });

    test('returns null for none or a key from a newer app', () {
      expect(DocumentType.fromWire(null), isNull);
      expect(DocumentType.fromWire('xx.unknown_type'), isNull);
    });
  });

  test('offeredIn lists the global types for anywhere else', () {
    final offered = DocumentType.offeredIn(HomeCountry.other);
    expect(offered, DocumentType.values.where((t) => t.country == null));
    expect(offered.first, DocumentType.passport);
  });

  test('offeredIn puts the country first and leaves out other countries', () {
    for (final country in HomeCountry.values) {
      final offered = DocumentType.offeredIn(country);
      expect(offered.every((t) => t.country == null || t.country == country), isTrue);
      final firstGlobal = offered.indexWhere((t) => t.country == null);
      expect(offered.skip(firstGlobal).every((t) => t.country == null), isTrue);
    }
  });

  group('suggestedReminders', () {
    const choices = [90, 60, 30, 14, 7, 1];

    test('a long renewal gets reminders before it should start', () {
      expect(DocumentType.passport.suggestedReminders(choices), [90, 60, 7]);
    });

    test('a short renewal gets closer reminders', () {
      expect(DocumentType.carInsurance.suggestedReminders(choices), [30, 14, 7]);
      expect(DocumentType.nationalId.suggestedReminders(choices), [60, 30, 7]);
    });

    test('stays within the choices', () {
      for (final type in DocumentType.values) {
        expect(choices, containsAll(type.suggestedReminders(choices)), reason: type.wire);
      }
    });
  });

  group('HomeCountry.fromRegion', () {
    test('knows the launch countries, in any case', () {
      expect(HomeCountry.fromRegion('AE'), HomeCountry.unitedArabEmirates);
      expect(HomeCountry.fromRegion('sa'), HomeCountry.saudiArabia);
    });

    test('anything else is somewhere else', () {
      expect(HomeCountry.fromRegion('GB'), HomeCountry.other);
      expect(HomeCountry.fromRegion(null), HomeCountry.other);
      expect(HomeCountry.fromRegion('other'), HomeCountry.other);
    });
  });

  test('a type sets a category the database accepts', () {
    for (final type in DocumentType.values) {
      expect(ItemCategory.values, contains(type.category));
    }
  });
}
