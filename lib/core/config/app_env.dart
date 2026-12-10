/// Build-time settings, passed with `--dart-define-from-file=config/dev.json`.
///
/// Only the anon (public) key ever goes in the app: never the service-role
/// key, a payment secret or a signing key.
abstract final class AppEnv {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  /// False when the app is run without the config file: the screens then
  /// keep showing their sample data, so design work still runs offline.
  static bool get hasBackend =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
