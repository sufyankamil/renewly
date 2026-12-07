/// Build-time configuration, passed with `--dart-define-from-file=env/<env>.json`.
///
/// Only public values belong here (Supabase URL and publishable key). Secrets such as the
/// AI provider key live in Supabase Edge Function secrets, never in the app.
abstract final class Env {
  static const appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isProd => appEnv == 'prod';
}
