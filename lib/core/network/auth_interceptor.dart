import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Ключ хранения Bearer-токена в [FlutterSecureStorage].
const String kAuthTokenStorageKey = 'auth_token';

/// Подставляет Bearer-токен в заголовок `Authorization`
/// для всех запросов, кроме `/login` и `/register`.
class AuthInterceptor extends Interceptor {
  /// Создаёт interceptor с доступом к защищённому хранилищу.
  AuthInterceptor(this._secureStorage);

  final FlutterSecureStorage _secureStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthPath(options.path)) {
      final token = await _secureStorage.read(key: kAuthTokenStorageKey);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  /// Публичные эндпоинты аутентификации не должны получать токен.
  bool _isPublicAuthPath(String path) {
    final normalized = path.split('?').first;
    return normalized.endsWith('/login') ||
        normalized.endsWith('/register') ||
        normalized == 'login' ||
        normalized == 'register';
  }
}
