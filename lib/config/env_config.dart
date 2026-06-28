enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromString(String raw) {
    return switch (raw.toLowerCase()) {
      'production' || 'prod' => AppEnvironment.production,
      'staging' || 'stage' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };
  }

  String get label => switch (this) {
        AppEnvironment.development => 'development',
        AppEnvironment.staging => 'staging',
        AppEnvironment.production => 'production',
      };
}

class EnvConfig {
  EnvConfig._();

  static const String _rawEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static AppEnvironment get environment =>
      AppEnvironment.fromString(_rawEnv);

  static bool get isDevelopment =>
      environment == AppEnvironment.development;

  static bool get isStaging => environment == AppEnvironment.staging;

  static bool get isProduction =>
      environment == AppEnvironment.production;

  /// Connect to Firebase Auth Emulator (bypasses reCAPTCHA). Start with:
  /// `firebase emulators:start --only auth` from flutter/
  static const bool useAuthEmulator = bool.fromEnvironment(
    'USE_AUTH_EMULATOR',
    defaultValue: false,
  );

  /// Fail fast if a production build still points at localhost.
  static void validateProductionConfig({required String apiBaseUrl}) {
    if (!isProduction) return;

    if (apiBaseUrl.contains('localhost') ||
        apiBaseUrl.contains('127.0.0.1') ||
        apiBaseUrl.contains('10.0.2.2')) {
      throw StateError(
        'Production build requires a remote API_BASE_URL '
        '(use scripts/run_prod.sh or --dart-define=API_BASE_URL=...)',
      );
    }
  }
}
