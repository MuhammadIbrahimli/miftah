import 'package:flutter/foundation.dart';

/// Временный автологин для локальной разработки.
///
/// **TEMPORARY** — удаляется скиллом `remove-dev-auto-login`.
/// Работает только в `kDebugMode`; в release/profile никогда не активен.
abstract final class DevAutoLogin {
  /// Главный выключатель. Поставь `false` или удали весь модуль через скилл.
  static const bool enabled = true;

  /// Email для автоматического входа.
  static const String email = 'muhammad@gmail.com';

  /// Пароль для автоматического входа.
  static const String password = 'muhammad_2006';

  /// После логина сразу открыть первый детский профиль (без экрана выбора).
  static const bool skipToFirstChild = true;

  /// Активен ли автологин в текущем запуске.
  static bool get isActive => kDebugMode && enabled;
}
