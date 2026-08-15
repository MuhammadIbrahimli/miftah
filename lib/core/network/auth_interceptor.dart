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
  String? _cachedToken;
  bool _tokenLoaded = false;
  Future<String?>? _tokenLoad;

  /// Возвращает токен, читая защищённое хранилище не более одного раза.
  Future<String?> readToken() {
    if (_tokenLoaded) {
      return Future<String?>.value(_cachedToken);
    }

    return _tokenLoad ??= _secureStorage
        .read(key: kAuthTokenStorageKey)
        .then((token) {
          _cachedToken = token;
          _tokenLoaded = true;
          return token;
        })
        .whenComplete(() => _tokenLoad = null);
  }

  /// Синхронизирует in-memory токен после login/register/logout.
  void cacheToken(String? token) {
    _cachedToken = token;
    _tokenLoaded = true;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthPath(options.path)) {
      final token = await readToken();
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
