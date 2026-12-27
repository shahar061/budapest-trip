/// Build-time settings, passed with `--dart-define-from-file=env.json` (see README).
/// None of these are secrets: the anon key and OAuth client IDs ship inside every app build.
abstract final class Config {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// The Web OAuth client that Supabase's Google provider already uses. Google puts it in the
  /// ID token's audience, which is what Supabase checks.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  /// The iOS OAuth client. Android needs no client ID here: it is matched by package name and
  /// signing-certificate SHA-1 in Google Cloud.
  static const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  /// The web app, whose API routes do the imports, directions and place search.
  static const webAppUrl = String.fromEnvironment('WEB_APP_URL', defaultValue: 'https://budapest-trip-three.vercel.app');

  /// Where crash reports go (Sentry > Project settings > Client keys). Not a secret: it can only add
  /// reports. Set it to nothing to build without them.
  static const sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: 'https://6f55f175fb56b0b9f0d2703c3c4e9ba2@o4512675721707520.ingest.de.sentry.io/4512675744841808',
  );

  static List<String> get missing => [
        if (supabaseUrl.isEmpty) 'SUPABASE_URL',
        if (supabaseAnonKey.isEmpty) 'SUPABASE_ANON_KEY',
        if (googleWebClientId.isEmpty) 'GOOGLE_WEB_CLIENT_ID',
      ];
}
