import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewly/core/database/app_database.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/subscriptions/presentation/view_models/subscription_form_view_model.dart';

import '../../../helpers/database.dart';
import '../../../helpers/due_items.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await DriftSettingsRepository(db).setCurrency('EUR');
  });

  tearDown(() => db.close());

  ProviderContainer create() => ProviderContainer.test(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      deviceCurrencyProvider.overrideWithValue('INR'),
      todayProvider.overrideWithValue(testToday),
    ],
  );

  test('a new subscription starts in the saved currency once settings have loaded', () async {
    // What the app does at start (app.dart): a listener, since a provider that is only read
    // is paused and its stream never loads.
    final container = create()..listen(appSettingsProvider, (_, _) {});
    await container.read(appSettingsProvider.future);

    final form = subscriptionFormViewModelProvider(null);
    container.listen(form, (_, _) {});

    expect(container.read(form).currency, 'EUR');
  });

  test('before settings load, the device currency is the fallback', () {
    final container = create();
    final form = subscriptionFormViewModelProvider(null);
    container.listen(form, (_, _) {});

    expect(container.read(form).currency, 'INR');
  });
}
