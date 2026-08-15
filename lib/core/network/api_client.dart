import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/env.dart';
import 'auth_interceptor.dart';
import 'debug_logging_interceptor.dart';

/// HTTP-клиент приложения на базе [Dio].
///
/// Настраивает базовый URL из [Env], подставляет Bearer-токен
/// через [AuthInterceptor] и логирует запросы в debug-режиме.
class ApiClient {
  /// Создаёт клиент с secure storage и опциональным кастомным [Dio].
  ApiClient({required FlutterSecureStorage secureStorage, Dio? dio})
    : _authInterceptor = AuthInterceptor(secureStorage),
      _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: Env.apiBaseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
              headers: const {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
            ),
          ) {
    _dio.interceptors.add(_authInterceptor);
    if (kDebugMode) {
      _dio.interceptors.add(DebugLoggingInterceptor());
    }
  }

  final Dio _dio;
  final AuthInterceptor _authInterceptor;

  /// Экземпляр [Dio] для выполнения запросов.
  Dio get dio => _dio;

  /// Возвращает Bearer-токен через общий in-memory кэш interceptor.
  Future<String?> readAuthToken() => _authInterceptor.readToken();

  /// Обновляет in-memory токен после успешной аутентификации.
  void cacheAuthToken(String token) => _authInterceptor.cacheToken(token);

  /// Очищает in-memory токен после выхода.
  void clearAuthToken() => _authInterceptor.cacheToken(null);

  /// Выполняет GET-запрос по [path].
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Выполняет POST-запрос по [path].
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Выполняет PUT-запрос по [path].
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Выполняет PATCH-запрос по [path].
  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  /// Выполняет DELETE-запрос по [path].
  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }
}
