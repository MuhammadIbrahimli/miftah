import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../models/entities.dart';

typedef TokenProvider = Future<String?> Function();

class AuthResult {
  const AuthResult({required this.token, required this.parent});
  final String token;
  final Parent parent;
}

class SaveProgressResult {
  const SaveProgressResult({required this.progress, required this.newBadges});
  final Progress progress;
  final List<Badge> newBadges;
}

class ApiClient {
  ApiClient({
    http.Client? client,
    required TokenProvider tokenProvider,
    String? baseUrl,
  }) : _client = client ?? http.Client(),
       _tokenProvider = tokenProvider,
       baseUrl = (baseUrl ?? AppConfig.apiBaseUrl).replaceFirst(
         RegExp(r'/$'),
         '',
       );

  final http.Client _client;
  final TokenProvider _tokenProvider;
  final String baseUrl;

  String mediaUrl(String path) {
    if (path.isEmpty || Uri.tryParse(path)?.hasScheme == true) return path;
    final normal = path
        .replaceFirst(RegExp(r'^/+'), '')
        .replaceFirst(RegExp(r'^media/+'), '');
    return '$baseUrl/media/$normal';
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) async {
    final body = await _request(
      'POST',
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': confirmation,
      },
    );
    return AuthResult(
      token: _requiredString(body, 'token'),
      parent: Parent.fromJson(_object(body['parent'])),
    );
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final body = await _request(
      'POST',
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    return AuthResult(
      token: _requiredString(body, 'token'),
      parent: Parent.fromJson(_object(body['parent'])),
    );
  }

  Future<void> logout() =>
      _request('POST', '/auth/logout', authenticated: true);

  Future<List<LearningModule>> lessons() async {
    final body = await _request('GET', '/lessons');
    return _objectList(
        body['data'] ?? body['modules'] ?? body,
      ).map(LearningModule.fromJson).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  Future<Lesson> lesson(String lessonId) async {
    final body = await _request('GET', '/lessons/$lessonId');
    return Lesson.fromJson(_object(body['data'] ?? body['lesson'] ?? body));
  }

  Future<List<Json>> avatars() async {
    final body = await _request('GET', '/avatars');
    return _objectList(body['data'] ?? body['avatars'] ?? body);
  }

  Future<List<Child>> children() async {
    final body = await _request('GET', '/children', authenticated: true);
    return _objectList(
      body['data'] ?? body['children'] ?? body,
    ).map(Child.fromJson).toList();
  }

  Future<Child> createChild({
    required String name,
    required int age,
    required String avatarId,
    String? pinCode,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'age': age,
      'avatar_id': avatarId,
    };
    if (pinCode != null && pinCode.isNotEmpty) body['pin_code'] = pinCode;
    final result = await _request(
      'POST',
      '/children',
      authenticated: true,
      body: body,
    );
    return Child.fromJson(_object(result['data'] ?? result['child'] ?? result));
  }

  Future<Child> updateChild(Child child) async {
    final result = await _request(
      'PATCH',
      '/children/${child.id}',
      authenticated: true,
      body: {'name': child.name, 'age': child.age, 'avatar_id': child.avatarId},
    );
    return Child.fromJson(_object(result['data'] ?? result['child'] ?? result));
  }

  Future<void> deleteChild(String childId) =>
      _request('DELETE', '/children/$childId', authenticated: true);

  Future<bool> verifyChildPin(String childId, String pin) async {
    final body = await _request(
      'POST',
      '/children/$childId/verify-pin',
      authenticated: true,
      body: {'pin_code': pin},
    );
    return body['valid'] == true;
  }

  Future<List<Progress>> progress(String childId) async {
    final body = await _request(
      'GET',
      '/children/$childId/progress',
      authenticated: true,
    );
    return _objectList(
      body['data'] ?? body['progress'] ?? body,
    ).map(Progress.fromJson).toList();
  }

  Future<SaveProgressResult> saveProgress(
    String childId,
    String lessonId,
    int stars,
  ) async {
    final body = await _request(
      'POST',
      '/children/$childId/progress',
      authenticated: true,
      body: {'lesson_id': lessonId, 'stars': stars.clamp(0, 3)},
    );
    final data = Progress.fromJson(_object(body['data'] ?? body));
    final badges = _objectList(
      body['newly_awarded_badges'],
    ).map(Badge.fromJson).toList();
    return SaveProgressResult(progress: data, newBadges: badges);
  }

  Future<List<Badge>> badges(String childId) async {
    final body = await _request(
      'GET',
      '/children/$childId/badges',
      authenticated: true,
    );
    return _objectList(
      body['data'] ?? body['badges'] ?? body,
    ).map(Badge.fromJson).toList();
  }

  Future<Json> _request(
    String method,
    String path, {
    bool authenticated = false,
    Json? body,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (authenticated) {
      final token = await _tokenProvider();
      if (token == null || token.isEmpty)
        throw const AppFailure(
          'Пожалуйста, войдите в аккаунт.',
          statusCode: 401,
        );
      headers['Authorization'] = 'Bearer $token';
    }
    final uri = Uri.parse('$baseUrl$path');
    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 15));
          break;
        case 'PATCH':
          response = await _client
              .patch(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 15));
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        default:
          throw StateError('Unsupported method');
      }
    } on AppFailure {
      rethrow;
    } catch (_) {
      throw const AppFailure(
        'Не удалось связаться с сервером. Проверьте подключение к интернету и попробуйте позже.',
      );
    }
    Json decoded = {};
    if (response.body.isNotEmpty) {
      try {
        decoded = _object(jsonDecode(response.body));
      } catch (_) {
        throw const AppFailure(
          'Сервер вернул непонятный ответ. Попробуйте позже.',
          statusCode: 500,
        );
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return decoded;
    throw _failure(response.statusCode, decoded);
  }

  AppFailure _failure(int status, Json body) {
    if (status == 401)
      return const AppFailure(
        'Сеанс завершился. Пожалуйста, войдите снова.',
        statusCode: 401,
      );
    if (status == 403)
      return const AppFailure('Нет доступа к этому профилю.', statusCode: 403);
    if (status == 404)
      return const AppFailure(
        'Контент не найден или временно недоступен.',
        statusCode: 404,
      );
    if (status == 429)
      return const AppFailure(
        'Слишком много попыток PIN. Пожалуйста, подождите и попробуйте позже.',
        statusCode: 429,
      );
    if (status == 422) {
      final raw = body['errors'] is Map ? body['errors'] as Map : const {};
      final errors = raw.map(
        (key, value) => MapEntry(
          '$key',
          value is List && value.isNotEmpty ? '${value.first}' : '$value',
        ),
      );
      return AppFailure(
        _string(body['message'], 'Проверьте заполнение полей.'),
        fieldErrors: errors,
        statusCode: 422,
      );
    }
    return AppFailure(
      _string(body['message'], 'Сервер временно недоступен. Попробуйте позже.'),
      statusCode: status,
    );
  }

  String _requiredString(Json json, String key) {
    final value = _string(json[key]);
    if (value.isEmpty)
      throw const AppFailure(
        'Сервер не передал данные для входа. Попробуйте позже.',
      );
    return value;
  }
}

Json _object(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
List<Json> _objectList(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];
String _string(dynamic value, [String fallback = '']) =>
    value?.toString() ?? fallback;
