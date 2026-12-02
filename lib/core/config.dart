/// Build-time configuration. Override per build with --dart-define, e.g.
///   flutter run --dart-define=CATALYST_ENV=production --dart-define=API_BASE=https://...
abstract final class AppConfig {
  static const catalystEnv = String.fromEnvironment('CATALYST_ENV', defaultValue: 'development');

  static const apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://gymapp-60092007262.development.catalystserverless.in/server/bulkup_api',
  );

  static bool get isProduction => catalystEnv == 'production';
}
