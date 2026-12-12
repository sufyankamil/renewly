import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_router.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/app_lock/data/app_lock_controller.dart';
import 'package:renewly/features/app_lock/presentation/views/app_lock_gate.dart';
import 'package:renewly/features/backup/data/backup_controller.dart';
import 'package:renewly/features/items/data/scan_cleanup.dart';
import 'package:renewly/features/reminders/data/notification_access.dart';
import 'package:renewly/features/reminders/data/reminder_sync.dart';
import 'package:renewly/features/settings/data/drift_settings_repository.dart';
import 'package:renewly/features/subscriptions/data/renewal_roll_forward.dart';
import 'package:renewly/features/sync/data/sync_controller.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

class RenewlyApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<RenewlyApp> createState() => _RenewlyAppState();
}

class _RenewlyAppState extends ConsumerState<RenewlyApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    ref
      // Start keeping reminders in step with the data for the life of the app.
      ..read(reminderSyncProvider)
      // Keep the settings loaded, so a screen that reads them once (the subscription form's
      // default currency) gets the saved value rather than the loading fallback. It must be
      // a listener: Riverpod pauses a provider that is only read, and its stream never loads.
      ..listenManual(appSettingsProvider, (_, _) {})
      // Back up and sync while someone is signed in.
      ..listenManual(syncControllerProvider, (_, _) {})
      // The automatic backup, once backup becomes available (signed in) and when it is due.
      ..listenManual(backupControllerProvider, (previous, next) {
        if (next.available && !(previous?.available ?? false)) {
          unawaited(ref.read(backupControllerProvider.notifier).backUpIfDue());
        }
      }, fireImmediately: true);
    // Renewal dates that passed while the app was closed move to their next cycle.
    unawaited(ref.read(renewalRollForwardProvider.notifier).run());
    // Scan images of documents that no longer exist (deleted elsewhere, unsaved scans).
    unawaited(ref.read(scanCleanupProvider.notifier).run());
    // Back in the foreground: the date or time zone may have changed.
    // App lock (#76): covers the screen when the app leaves the foreground, and locks it
    // again after a while away.
    final appLock = ref.read(appLockControllerProvider.notifier);
    _lifecycle = AppLifecycleListener(
      onInactive: appLock.obscured,
      onHide: appLock.left,
      onResume: () {
        appLock.returned();
        unawaited(_onResume());
      },
    );
  }

  Future<void> _onResume() async {
    // Changes made on another device while this one was in the background.
    unawaited(ref.read(syncControllerProvider.notifier).syncNow());
    unawaited(ref.read(backupControllerProvider.notifier).backUpIfDue());
    await ref.read(renewalRollForwardProvider.notifier).run();
    if (!mounted) return;
    // Notifications may have been turned on or off in the system settings.
    unawaited(ref.read(notificationAccessProvider.notifier).refresh());
    await ref.read(reminderSyncProvider.notifier).refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Light only for now; dark mode comes in a later update.
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: ref.watch(appRouterProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: appLocales,
      builder: (context, child) => AppLockGate(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// The languages Renewly speaks, English first: when the phone's language isn't one of them,
/// Flutter falls back to the first in this list (#77).
final List<Locale> appLocales = [
  const Locale('en'),
  ...AppLocalizations.supportedLocales.where((l) => l.languageCode != 'en'),
];
