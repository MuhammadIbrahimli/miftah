import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/network/error_message_mapper.dart';

void main() {
  group('ErrorMessageMapper', () {
    test('сетевые типы Dio', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        final error = DioException(
          requestOptions: RequestOptions(path: '/'),
          type: type,
          message: 'Technical Dio message',
        );
        expect(
          ErrorMessageMapper.map(error),
          'Нет связи. Проверьте интернет и попробуйте снова',
        );
      }
    });

    test('HTTP-коды', () {
      String mapCode(int code) {
        return ErrorMessageMapper.map(
          DioException(
            requestOptions: RequestOptions(path: '/'),
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: RequestOptions(path: '/'),
              statusCode: code,
              data: {'message': 'Raw English API message'},
            ),
            message: 'Http status error [$code]',
          ),
        );
      }

      expect(mapCode(401), 'Нужно войти снова');
      expect(mapCode(403), 'Нет доступа к этому действию');
      expect(mapCode(404), 'Не удалось найти данные');
      expect(mapCode(422), 'Проверьте введённые данные');
      expect(mapCode(429), 'Слишком много попыток. Подождите немного');
      expect(mapCode(500), 'Сервер временно недоступен. Попробуйте позже');
      expect(mapCode(503), 'Сервер временно недоступен. Попробуйте позже');
    });

    test('лимит профилей 422', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/children'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/children'),
          statusCode: 422,
          data: {
            'message': 'Child profile limit reached',
            'errors': {
              'children': ['Maximum of 4 children allowed'],
            },
          },
        ),
      );

      expect(ErrorMessageMapper.isChildProfileLimitError(error), isTrue);
      expect(ErrorMessageMapper.map(error), 'Достигнут лимит в 4 профиля');
    });

    test('неизвестная ошибка не светит toString', () {
      final message = ErrorMessageMapper.map(StateError('Неожиданный формат'));
      expect(message, 'Что-то пошло не так. Попробуйте ещё раз');
      expect(message.contains('Неожиданный'), isFalse);
      expect(message.contains('StateError'), isFalse);
    });

    test('сырой message Laravel не попадает в UI', () {
      final message = ErrorMessageMapper.map(
        DioException(
          requestOptions: RequestOptions(path: '/'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/'),
            statusCode: 422,
            data: {
              'message': 'The email has already been taken.',
              'errors': {
                'email': ['The email has already been taken.'],
              },
            },
          ),
          message: 'This exception was thrown because...',
        ),
      );

      expect(message, 'Проверьте введённые данные');
      expect(message.toLowerCase().contains('email'), isFalse);
      expect(message.contains('exception'), isFalse);
    });
  });
}
