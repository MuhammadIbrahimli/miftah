class AppConfig {
  const AppConfig._();
  static const String defaultProductionUrl = 'https://api.miftah.app/api/v1';
  static String get apiBaseUrl => const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultProductionUrl,
  ).replaceFirst(RegExp(r'/$'), '');
  static bool get isDevelopment =>
      const String.fromEnvironment('APP_ENV', defaultValue: 'production') ==
      'development';
}

class AppFailure implements Exception {
  const AppFailure(
    this.message, {
    this.fieldErrors = const {},
    this.statusCode,
  });
  final String message;
  final Map<String, String> fieldErrors;
  final int? statusCode;
  @override
  String toString() => message;
}
