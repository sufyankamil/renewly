import 'package:renewly/core/config/env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'supabase_client.g.dart';

/// Whether this build was given a Supabase project (`env/<env>.json`).
bool get supabaseConfigured => Env.supabaseUrl.isNotEmpty && Env.supabasePublishableKey.isNotEmpty;

/// Sets up Supabase before the first frame, if this build has a project. Without one the app
/// still works fully offline; only accounts are unavailable.
Future<void> initSupabase() async {
  if (!supabaseConfigured) return;
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabasePublishableKey);
}

/// The Supabase client, or null when this build has no project configured.
@Riverpod(keepAlive: true)
SupabaseClient? supabaseClient(Ref ref) => supabaseConfigured ? Supabase.instance.client : null;
