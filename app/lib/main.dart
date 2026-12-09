import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/app.dart';
import 'package:renewly/core/services/device_preferences.dart';

/// Bootstrap only. App-wide setup (database, notifications, Supabase) is added here by
/// the issues that introduce them, never feature logic.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loaded before the first frame, so the router knows whether to show onboarding.
  final preferences = await SharedDevicePreferences.load();
  runApp(
    ProviderScope(
      overrides: [devicePreferencesProvider.overrideWithValue(preferences)],
      child: const RenewlyApp(),
    ),
  );
}
