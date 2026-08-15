import 'package:dio/dio.dart';

/// Логирует HTTP-запросы и ответы (подключается только в debug-режиме).
class DebugLoggingInterceptor extends LogInterceptor {
  /// Создаёт interceptor с компактным логированием без больших JSON-тел.
  ///
  /// Полные body заметно тормозят debug-сборку на физическом устройстве и
  /// могут содержать пароль или Bearer-токен.
  DebugLoggingInterceptor()
    : super(
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      );
}
