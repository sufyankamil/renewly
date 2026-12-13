import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/features/items/domain/document_type.dart';
import 'package:renewly/features/items/presentation/widgets/document_type_ui.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('every type, checklist step and country is named in English and Arabic', () {
    final labels = <(String, String)>[
      for (final t in DocumentType.values) (t.label(en), t.label(ar)),
      for (final s in ChecklistStep.values) (s.label(en), s.label(ar)),
      for (final c in HomeCountry.values) (c.label(en), c.label(ar)),
    ];
    for (final (english, arabic) in labels) {
      expect(english, isNotEmpty);
      expect(arabic, isNotEmpty);
      expect(arabic, isNot(english), reason: '"$english" is not translated');
    }
  });

  test('type names are unique within each language', () {
    for (final l10n in [en, ar]) {
      final names = DocumentType.values.map((t) => t.label(l10n)).toList();
      expect(names.toSet(), hasLength(names.length));
    }
  });

  test('a stored key is shown by name, as Other type when unknown, or not at all', () {
    expect(docTypeLabel('passport', en), 'Passport');
    expect(docTypeLabel('xx.from_a_newer_app', en), 'Other type');
    expect(docTypeLabel(null, en), isNull);
  });

  test('the typical renewal time reads well', () {
    expect(en.docTypeLeadTime(1), 'Renewal usually takes about 1 day');
    expect(en.docTypeLeadTime(60), 'Renewal usually takes about 60 days');
    expect(ar.docTypeLeadTime(60), contains('60'));
  });
}
