import 'package:dio/dio.dart';

/// Логирует HTTP-запросы и ответы (подключается только в debug-режиме).
class DebugLoggingInterceptor extends LogInterceptor {
  /// Создаёт interceptor с подробным логированием тела запроса и ответа.
  DebugLoggingInterceptor()
    : super(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
      );
}
