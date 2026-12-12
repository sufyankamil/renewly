import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:renewly/app.dart';
import 'package:renewly/core/network/supabase_client.dart';
import 'package:renewly/core/services/device_preferences.dart';

/// Bootstrap only. App-wide setup (database, notifications, Supabase) is added here by
/// the issues that introduce them, never feature logic.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Arabic dates use the same 0-9 digits as the rest of the app, as is usual in the UAE (#77).
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  // Loaded before the first frame, so the router knows whether to show onboarding.
  final preferences = await SharedDevicePreferences.load();
  // Restores a saved session too, so a signed-in user stays signed in.
  await initSupabase();
  runApp(
    ProviderScope(
      overrides: [devicePreferencesProvider.overrideWithValue(preferences)],
      child: const RenewlyApp(),
    ),
  );
}
