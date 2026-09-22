import 'dart:io';

import 'package:dio/dio.dart';

/// Категория сбоя проверки чтения или загрузки модели.
enum RecitationFailureKind {
  /// Нет сети или таймаут.
  network,

  /// На диске нет места под файл модели.
  diskFull,

  /// Пользователь отменил загрузку.
  cancelled,

  /// Файл модели ещё не скачан.
  notDownloaded,

  /// Нет разрешения на микрофон.
  permissionDenied,

  /// Whisper вернул пустой текст.
  emptyTranscript,

  /// Сбой локального инференса.
  inference,

  /// Ошибка Laravel API.
  api,
}

/// Исключение модуля проверки чтения с понятным текстом для UI.
class RecitationException implements Exception {
  /// Создаёт исключение [kind] с опциональным [message].
  const RecitationException(this.kind, [this.message]);

  /// Категория сбоя.
  final RecitationFailureKind kind;

  /// Внутреннее уточнение (не показываем сырым пользователю).
  final String? message;

  /// Текст для SnackBar / диалога.
  String get userMessage {
    switch (kind) {
      case RecitationFailureKind.network:
        return 'Нет связи. Проверьте интернет и попробуйте снова';
      case RecitationFailureKind.diskFull:
        return 'Не хватает места на устройстве. Освободите около 250 МБ и попробуйте снова';
      case RecitationFailureKind.cancelled:
        return 'Загрузка отменена';
      case RecitationFailureKind.notDownloaded:
        return 'Сначала нужно скачать модуль проверки чтения';
      case RecitationFailureKind.permissionDenied:
        return 'Разреши микрофон, чтобы проверить чтение';
      case RecitationFailureKind.emptyTranscript:
        return 'Не получилось разобрать речь. Попробуй прочитать ещё раз';
      case RecitationFailureKind.inference:
        return 'Не удалось распознать запись. Попробуй ещё раз';
      case RecitationFailureKind.api:
        return message ?? 'Что-то пошло не так. Попробуйте ещё раз';
    }
  }

  /// `true`, если ошибка — нехватка места на диске.
  static bool isDiskFull(Object error) {
    if (error is RecitationException) {
      return error.kind == RecitationFailureKind.diskFull;
    }
    if (error is FileSystemException) {
      final code = error.osError?.errorCode;
      if (code == 28 || code == 112) {
        return true;
      }
      final text = '${error.osError?.message ?? ''} ${error.message}'
          .toLowerCase();
      return text.contains('no space') ||
          text.contains('not enough space') ||
          text.contains('disk full');
    }
    if (error is DioException && error.error != null) {
      return isDiskFull(error.error!);
    }
    return false;
  }

  /// `true`, если запрос/загрузка отменены.
  static bool isCancelled(Object error) {
    if (error is RecitationException) {
      return error.kind == RecitationFailureKind.cancelled;
    }
    return error is DioException && error.type == DioExceptionType.cancel;
  }

  @override
  String toString() => 'RecitationException($kind, $message)';
}
