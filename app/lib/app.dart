import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/core/router/app_router.dart';
import 'package:renewly/core/theme/app_theme.dart';
import 'package:renewly/features/reminders/data/reminder_sync.dart';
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
    // Start keeping reminders in step with the data for the life of the app.
    ref.read(reminderSyncProvider);
    // Back in the foreground: the date or time zone may have changed.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(ref.read(reminderSyncProvider.notifier).refresh()),
    );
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
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: ref.watch(appRouterProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
