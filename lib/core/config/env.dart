import 'package:flutter/foundation.dart';

/// Конфигурация окружения приложения (dev / prod).
abstract final class Env {
  /// Базовый URL API для разработки (локальный Laravel по LAN).
  ///
  /// Для эмулятора Android используйте `http://10.0.2.2:8000/api/v1`.
  static const String apiBaseUrlDev = 'http://192.168.100.71:8000/api/v1';

  /// Базовый URL API для production.
  static const String apiBaseUrlProd = 'https://api.miftah.app/api/v1';

  /// Опциональный URL из `--dart-define=MIFTAH_API_BASE_URL=...`.
  static const String apiBaseUrlOverride = String.fromEnvironment(
    'MIFTAH_API_BASE_URL',
  );

  /// Активный базовый URL.
  ///
  /// Debug/profile по умолчанию используют LAN, release — production.
  /// Любой режим можно явно переопределить через `MIFTAH_API_BASE_URL`.
  static String get apiBaseUrl {
    final override = apiBaseUrlOverride.trim();
    if (override.isNotEmpty) {
      return override;
    }
    return kReleaseMode ? apiBaseUrlProd : apiBaseUrlDev;
  }

  /// Базовый URL медиафайлов, выводится из [apiBaseUrl].
  ///
  /// Файлы идут через API, а не через прямой `/storage`: только у маршрутов
  /// `api/*` есть CORS-заголовки, без которых Flutter Web не грузит картинки.
  static String get mediaBaseUrl =>
      '${apiBaseUrl.replaceFirst(RegExp(r'/$'), '')}/media';
}
