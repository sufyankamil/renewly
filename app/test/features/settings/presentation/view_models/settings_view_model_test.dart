import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/domain/settings_repository.dart';
import 'package:renewly/features/settings/presentation/view_models/settings_view_model.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  late _MockSettingsRepository repository;
  late StreamController<AppSettings> settings;

  setUpAll(() => registerFallbackValue(ReminderTime.standard));

  setUp(() {
    repository = _MockSettingsRepository();
    settings = StreamController<AppSettings>.broadcast();
    when(() => repository.watch()).thenAnswer((_) => settings.stream);
    when(() => repository.setReminderTime(any())).thenAnswer((_) async {});
    when(() => repository.setCurrency(any())).thenAnswer((_) async {});
  });

  tearDown(() => settings.close());

  ProviderContainer create() {
    final container = ProviderContainer.test(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        deviceCurrencyProvider.overrideWithValue('AED'),
        appVersionProvider.overrideWithValue(const AsyncData('1.2.3 (4)')),
      ],
    )..listen(settingsViewModelProvider, (_, _) {});
    return container;
  }

  Future<SettingsState> next(ProviderContainer container, AppSettings value) async {
    settings.add(value);
    await pumpEventQueue();
    return container.read(settingsViewModelProvider).requireValue;
  }

  test('shows the saved settings, the device currency and the version', () async {
    final container = create();

    final state = await next(
      container,
      const AppSettings(reminderTime: ReminderTime(7, 30), currency: 'EUR'),
    );

    expect(
      state,
      const SettingsState(
        reminderTime: ReminderTime(7, 30),
        currency: 'EUR',
        deviceCurrency: 'AED',
        appVersion: '1.2.3 (4)',
      ),
    );
    expect(state.effectiveCurrency, 'EUR');
  });

  test('without a picked currency, new subscriptions use the device one', () async {
    final state = await next(create(), const AppSettings());

    expect(state.currency, isNull);
    expect(state.effectiveCurrency, 'AED');
    expect(state.reminderTime, ReminderTime.standard);
  });

  test('changes are saved through the repository', () async {
    final container = create();
    final viewModel = container.read(settingsViewModelProvider.notifier);

    expect(await viewModel.setReminderTime(const ReminderTime(20, 15)), isTrue);
    expect(await viewModel.setCurrency('GBP'), isTrue);
    expect(await viewModel.setCurrency(null), isTrue);

    verify(() => repository.setReminderTime(const ReminderTime(20, 15))).called(1);
    verify(() => repository.setCurrency('GBP')).called(1);
    verify(() => repository.setCurrency(null)).called(1);
  });

  test('a failed save is reported', () async {
    when(() => repository.setCurrency(any())).thenThrow(Exception('disk full'));
    final viewModel = create().read(settingsViewModelProvider.notifier);

    expect(await viewModel.setCurrency('GBP'), isFalse);
  });

  test('a load error is exposed', () async {
    final container = create();
    settings.addError(Exception('broken'));
    await pumpEventQueue();

    expect(container.read(settingsViewModelProvider).hasError, isTrue);
  });

  test('the default currency provider follows the setting', () async {
    final container = ProviderContainer.test(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        deviceCurrencyProvider.overrideWithValue('AED'),
      ],
    )..listen(defaultCurrencyProvider, (_, _) {});
    expect(container.read(defaultCurrencyProvider), 'AED');

    settings.add(const AppSettings(currency: 'EUR'));
    await pumpEventQueue();
    expect(container.read(defaultCurrencyProvider), 'EUR');

    settings.add(const AppSettings());
    await pumpEventQueue();
    expect(container.read(defaultCurrencyProvider), 'AED');
  });
}
