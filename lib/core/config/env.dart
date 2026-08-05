/// Конфигурация окружения приложения (dev / prod).
abstract final class Env {
  /// Базовый URL API для разработки (локальный Laravel по LAN).
  ///
  /// Для эмулятора Android используйте `http://10.0.2.2:8000/api/v1`.
  static const String apiBaseUrlDev = 'http://192.168.100.34:8000/api/v1';

  /// Базовый URL API для production.
  static const String apiBaseUrlProd = 'https://api.miftah.app/api/v1';

  /// Активный базовый URL.
  ///
  /// Временно всегда [apiBaseUrlDev], чтобы release APK ходил на локальный
  /// Laravel по LAN. Перед релизом в стор вернуть:
  /// `import 'package:flutter/foundation.dart';`
  /// и `kDebugMode ? apiBaseUrlDev : apiBaseUrlProd`.
  static String get apiBaseUrl => apiBaseUrlDev;

  /// Базовый URL медиафайлов, выводится из [apiBaseUrl].
  ///
  /// Файлы идут через API, а не через прямой `/storage`: только у маршрутов
  /// `api/*` есть CORS-заголовки, без которых Flutter Web не грузит картинки.
  static String get mediaBaseUrl =>
      '${apiBaseUrl.replaceFirst(RegExp(r'/$'), '')}/media';
}
