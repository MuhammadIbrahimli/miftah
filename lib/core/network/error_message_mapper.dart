import 'package:dio/dio.dart';

/// Преобразует исключения API/сети в понятные русские сообщения для UI.
///
/// Никогда не возвращает сырые тексты Laravel, Dio или [Object.toString].
abstract final class ErrorMessageMapper {
  /// Человекочитаемое сообщение для показа пользователю.
  static String map(Object error) {
    if (isChildProfileLimitError(error)) {
      return 'Достигнут лимит в 4 профиля';
    }

    if (error is DioException) {
      return _mapDio(error);
    }

    return 'Что-то пошло не так. Попробуйте ещё раз';
  }

  /// Проверяет, что ошибка — 422 из‑за лимита профилей детей.
  static bool isChildProfileLimitError(Object error) {
    if (error is! DioException || error.response?.statusCode != 422) {
      return false;
    }

    final data = error.response?.data;
    if (data is! Map) {
      return false;
    }

    final errors = data['errors'];
    if (errors is Map && errors.containsKey('children')) {
      return true;
    }

    final message = data['message']?.toString().toLowerCase() ?? '';
    return message.contains('limit') && message.contains('child');
  }

  static String _mapDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'Нет связи. Проверьте интернет и попробуйте снова';
      case DioExceptionType.cancel:
        return 'Запрос отменён';
      case DioExceptionType.badCertificate:
        return 'Небезопасное соединение. Попробуйте позже';
      case DioExceptionType.badResponse:
        return _mapStatusCode(error.response?.statusCode);
      case DioExceptionType.transformTimeout:
        return 'Не удалось обработать ответ сервера';
      case DioExceptionType.unknown:
        if (error.response == null) {
          return 'Нет связи. Проверьте интернет и попробуйте снова';
        }
        return _mapStatusCode(error.response?.statusCode);
    }
  }

  static String _mapStatusCode(int? statusCode) {
    if (statusCode == null) {
      return 'Что-то пошло не так. Попробуйте ещё раз';
    }

    if (statusCode == 401) {
      return 'Нужно войти снова';
    }
    if (statusCode == 403) {
      return 'Нет доступа к этому действию';
    }
    if (statusCode == 404) {
      return 'Не удалось найти данные';
    }
    if (statusCode == 422) {
      return 'Проверьте введённые данные';
    }
    if (statusCode == 429) {
      return 'Слишком много попыток. Подождите немного';
    }
    if (statusCode >= 500 && statusCode < 600) {
      return 'Сервер временно недоступен. Попробуйте позже';
    }

    return 'Что-то пошло не так. Попробуйте ещё раз';
  }
}

/// Совместимость со старыми вызовами: делегирует в [ErrorMessageMapper].
String apiErrorMessage(Object error) => ErrorMessageMapper.map(error);

/// Совместимость со старыми вызовами: делегирует в [ErrorMessageMapper].
bool isChildProfileLimitError(Object error) =>
    ErrorMessageMapper.isChildProfileLimitError(error);
