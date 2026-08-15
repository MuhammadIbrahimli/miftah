import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/auth_interceptor.dart';
import '../../../core/network/providers.dart';
import '../domain/models/auth_response.dart';

part 'auth_repository.g.dart';

/// Репозиторий аутентификации: register / login / logout.
class AuthRepository {
  /// Создаёт репозиторий с HTTP-клиентом и secure storage.
  AuthRepository({
    required this.apiClient,
    required this.secureStorage,
    this.database,
  });

  /// HTTP-клиент для auth-эндпоинтов.
  final ApiClient apiClient;

  /// Хранилище Bearer-токена.
  final FlutterSecureStorage secureStorage;

  /// Локальный профильный кэш, очищаемый при logout.
  final AppDatabase? database;

  /// Регистрирует родителя и сохраняет токен при успехе.
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );

    final auth = AuthResponse.fromJson(_asJsonMap(response.data));
    await secureStorage.write(key: kAuthTokenStorageKey, value: auth.token);
    apiClient.cacheAuthToken(auth.token);
    return auth;
  }

  /// Выполняет вход и сохраняет токен при успехе.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );

    final auth = AuthResponse.fromJson(_asJsonMap(response.data));
    await secureStorage.write(key: kAuthTokenStorageKey, value: auth.token);
    apiClient.cacheAuthToken(auth.token);
    return auth;
  }

  /// Выходит из сессии на сервере и удаляет локальный токен при успехе.
  Future<void> logout() async {
    await apiClient.post<Map<String, dynamic>>('/auth/logout');
    await secureStorage.delete(key: kAuthTokenStorageKey);
    apiClient.clearAuthToken();
    await database?.clearProfileData();
  }

  /// Проверяет, сохранён ли Bearer-токен локально.
  Future<bool> hasToken() async {
    final token = await apiClient.readAuthToken();
    return token != null && token.isNotEmpty;
  }

  Map<String, dynamic> _asJsonMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw StateError('Неожиданный формат ответа auth API');
  }
}

/// Провайдер [AuthRepository].
@Riverpod(keepAlive: true)
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepository(
    apiClient: ref.watch(apiClientProvider),
    secureStorage: ref.watch(secureStorageProvider),
    database: ref.watch(appDatabaseProvider),
  );
}
