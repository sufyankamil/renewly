import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:renewly/core/services/app_info.dart';
import 'package:renewly/core/services/clock.dart';
import 'package:renewly/core/services/device_preferences.dart';
import 'package:renewly/core/services/file_sharer.dart';
import 'package:renewly/core/services/locale_currency.dart';
import 'package:renewly/features/export/data/data_exporter.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/domain/notification_permission.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/settings/domain/app_settings.dart';
import 'package:renewly/features/settings/domain/settings_repository.dart';
import 'package:renewly/features/settings/presentation/view_models/settings_view_model.dart';

import '../../../../helpers/notifications.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

class _MockExporter extends Mock implements DataExporter;

class _MockSharer extends Mock implements FileSharer;

void main() {
  late _MockSettingsRepository repository;
  late StreamController<AppSettings> settings;
  late FakeNotificationPermission permission;

  setUpAll(() => registerFallbackValue(ReminderTime.standard));

  setUp(() {
    repository = _MockSettingsRepository();
    permission = FakeNotificationPermission();
    settings = StreamController<AppSettings>.broadcast();
    when(() => repository.watch()).thenAnswer((_) => settings.stream);
    when(() => repository.setReminderTime(any())).thenAnswer((_) async {});
    when(() => repository.setCurrency(any())).thenAnswer((_) async {});
    when(() => repository.setDocumentReminders(on: any(named: 'on'))).thenAnswer((_) async {});
    when(() => repository.setSubscriptionReminders(on: any(named: 'on'))).thenAnswer((_) async {});
  });

  tearDown(() => settings.close());

  // Waits for the notification state, so the ViewModel has settled before settings arrive.
  Future<ProviderContainer> create({List<Override> extra = const []}) async {
    final container = ProviderContainer.test(
      overrides: [
        ...extra,
        devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
        settingsRepositoryProvider.overrideWithValue(repository),
        deviceCurrencyProvider.overrideWithValue('AED'),
        appVersionProvider.overrideWithValue(const AsyncData('1.2.3 (4)')),
        notificationPermissionProvider.overrideWithValue(permission),
      ],
    )..listen(settingsViewModelProvider, (_, _) {});
    await container.read(notificationAccessProvider.future);
    await pumpEventQueue();
    return container;
  }

  Future<SettingsState> next(ProviderContainer container, AppSettings value) async {
    settings.add(value);
    await pumpEventQueue();
    return container.read(settingsViewModelProvider).requireValue;
  }

  test('shows the saved settings, the device currency and the version', () async {
    final container = await create();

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
        notifications: NotificationAccess.granted,
      ),
    );
    expect(state.effectiveCurrency, 'EUR');
  });

  test('without a picked currency, new subscriptions use the device one', () async {
    final state = await next(await create(), const AppSettings());

    expect(state.currency, isNull);
    expect(state.effectiveCurrency, 'AED');
    expect(state.reminderTime, ReminderTime.standard);
  });

  test('changes are saved through the repository', () async {
    final container = await create();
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
    final viewModel = (await create()).read(settingsViewModelProvider.notifier);

    expect(await viewModel.setCurrency('GBP'), isFalse);
  });

  test('a load error is exposed', () async {
    final container = await create();
    settings.addError(Exception('broken'));
    await pumpEventQueue();

    expect(container.read(settingsViewModelProvider).hasError, isTrue);
  });

  test('the default currency provider follows the setting', () async {
    final container = ProviderContainer.test(
      overrides: [
        devicePreferencesProvider.overrideWithValue(InMemoryDevicePreferences()),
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

  test('shows whether notifications are on, and turning them on asks the first time', () async {
    permission.access = NotificationAccess.notAsked;
    final container = await create();
    expect((await next(container, const AppSettings())).notifications, NotificationAccess.notAsked);

    await container.read(settingsViewModelProvider.notifier).turnOnNotifications();
    await pumpEventQueue();

    expect(permission.requests, 1);
    expect((await next(container, const AppSettings())).notifications, NotificationAccess.granted);
  });

  test('shows and saves which kinds of reminders are on (#73)', () async {
    final container = await create();
    final state = await next(container, const AppSettings(documentReminders: false));
    expect(state.documentReminders, isFalse);
    expect(state.subscriptionReminders, isTrue);

    final viewModel = container.read(settingsViewModelProvider.notifier);
    expect(await viewModel.setDocumentReminders(on: true), isTrue);
    expect(await viewModel.setSubscriptionReminders(on: false), isTrue);
    verify(() => repository.setDocumentReminders(on: true)).called(1);
    verify(() => repository.setSubscriptionReminders(on: false)).called(1);
  });

  test('a reminder switch that fails to save is reported', () async {
    when(() => repository.setSubscriptionReminders(on: any(named: 'on')))
        .thenThrow(Exception('disk full'));
    final viewModel = (await create()).read(settingsViewModelProvider.notifier);

    expect(await viewModel.setSubscriptionReminders(on: false), isFalse);
  });

  group('export (#74)', () {
    late _MockExporter exporter;
    late _MockSharer sharer;
    final zip = File('renewly-export-2026-12-12.zip');

    setUpAll(() => registerFallbackValue(File('')));

    setUp(() {
      exporter = _MockExporter();
      sharer = _MockSharer();
      when(
        () => sharer.share(
          any(),
          mimeType: any(named: 'mimeType'),
          origin: any(named: 'origin'),
        ),
      ).thenAnswer((_) async {});
    });

    Future<ProviderContainer> withExport() => create(
      extra: [
        dataExporterProvider.overrideWithValue(exporter),
        fileSharerProvider.overrideWithValue(sharer),
        todayProvider.overrideWithValue(DateTime(2026, 12, 12)),
      ],
    );

    test("writes today's export and shares the zip from where it was tapped", () async {
      when(() => exporter.export(today: DateTime(2026, 12, 12))).thenAnswer((_) async => zip);
      const origin = Rect.fromLTWH(0, 400, 390, 56);

      expect(
        await (await withExport())
            .read(settingsViewModelProvider.notifier)
            .exportData(origin: origin),
        isTrue,
      );

      verify(() => sharer.share(zip, mimeType: 'application/zip', origin: origin)).called(1);
    });

    test('a failed export is reported and shares nothing', () async {
      when(() => exporter.export(today: any(named: 'today')))
          .thenThrow(const FileSystemException('disk full'));

      expect(
        await (await withExport()).read(settingsViewModelProvider.notifier).exportData(),
        isFalse,
      );

      verifyNever(
        () => sharer.share(
          any(),
          mimeType: any(named: 'mimeType'),
          origin: any(named: 'origin'),
        ),
      );
    });
  });
}
