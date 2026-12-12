import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:renewly/core/config/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_client.g.dart';

/// Whether this build was given a Supabase project (`env/<env>.json`).
bool get supabaseConfigured => Env.supabaseUrl.isNotEmpty && Env.supabasePublishableKey.isNotEmpty;

/// Sets up Supabase before the first frame, if this build has a project. Without one the app
/// still works fully offline; only accounts are unavailable.
Future<void> initSupabase() async {
  if (!supabaseConfigured) {
    // Easy to miss when running from an IDE or a bare `flutter run`: sign-in then says
    // "Accounts are coming soon". Debug builds only, and it names no personal data.
    if (kDebugMode) {
      developer.log(
        'No Supabase project in this build, so accounts are off. Run with '
        '--dart-define-from-file=env/dev.json (copy env/dev.json.example first).',
        name: 'renewly',
      );
    }
    return;
  }
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabasePublishableKey);
}

/// The Supabase client, or null when this build has no project configured.
@Riverpod(keepAlive: true)
SupabaseClient? supabaseClient(Ref ref) => supabaseConfigured ? Supabase.instance.client : null;
