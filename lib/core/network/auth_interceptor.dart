import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../dev/agent_debug_log.dart';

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
  ///
  /// Повреждённые EncryptedSharedPreferences после переустановки APK
  /// (BAD_DECRYPT) не должны ронять публичные запросы вроде GET /avatars.
  Future<String?> readToken() {
    if (_tokenLoaded) {
      return Future<String?>.value(_cachedToken);
    }

    return _tokenLoad ??= _readTokenSafely();
  }

  Future<String?> _readTokenSafely() async {
    try {
      final token = await _secureStorage.read(key: kAuthTokenStorageKey);
      final usable =
          token != null &&
          token.isNotEmpty &&
          token != 'Data has been reset';
      _cachedToken = usable ? token : null;
      _tokenLoaded = true;
      return _cachedToken;
    } catch (e) {
      // #region agent log
      agentDebugLog(
        location: 'auth_interceptor.dart:_readTokenSafely',
        message: 'secure storage read failed, continue without token',
        hypothesisId: 'E',
        data: {
          'errorType': '${e.runtimeType}',
          'error': e.toString(),
        },
      );
      // #endregion
      try {
        await _secureStorage.deleteAll();
      } catch (_) {}
      _cachedToken = null;
      _tokenLoaded = true;
      return null;
    } finally {
      _tokenLoad = null;
    }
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
    try {
      if (!_isPublicAuthPath(options.path)) {
        final token = await readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      }
      // #region agent log
      if (options.path.contains('avatars')) {
        agentDebugLog(
          location: 'auth_interceptor.dart:onRequest',
          message: 'avatars request after interceptor',
          hypothesisId: 'E',
          data: {
            'path': options.path,
            'baseUrl': options.baseUrl,
            'uri': options.uri.toString(),
            'hasAuthHeader': options.headers.containsKey('Authorization'),
          },
        );
      }
      // #endregion
      handler.next(options);
    } catch (e) {
      // #region agent log
      agentDebugLog(
        location: 'auth_interceptor.dart:onRequest:error',
        message: 'interceptor failed before request',
        hypothesisId: 'E',
        data: {
          'path': options.path,
          'errorType': '${e.runtimeType}',
          'error': e.toString(),
        },
      );
      // #endregion
      handler.next(options);
    }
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
