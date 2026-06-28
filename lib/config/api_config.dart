import 'env_config.dart';

class ApiConfig {
  /// Override with `--dart-define=API_BASE_URL=https://your-api.example.com`
  ///
  /// Local Android emulator: `http://10.0.2.2:3000`
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  static void validate() {
    EnvConfig.validateProductionConfig(apiBaseUrl: baseUrl);
  }
}
