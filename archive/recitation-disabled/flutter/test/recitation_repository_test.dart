import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/recitation/data/recitation_repository.dart';
import 'package:miftah/features/recitation/domain/models/recitation_word.dart';

void main() {
  test(
    'check отправляет ayah_id и transcribed_text, разбирает words',
    () async {
      late RequestOptions captured;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              captured = options;
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 201,
                  data: {
                    'data': {
                      'overall_correct': false,
                      'similarity_score': 0.75,
                      'words': [
                        {
                          'position': 0,
                          'expected': 'قُلْ',
                          'status': 'correct',
                        },
                        {
                          'position': 1,
                          'expected': 'هُوَ',
                          'status': 'missing',
                        },
                        {
                          'position': 2,
                          'expected': 'اللَّهُ',
                          'status': 'correct',
                        },
                        {
                          'position': 3,
                          'expected': 'أَحَدٌ',
                          'status': 'substituted',
                          'actual': 'واحد',
                        },
                      ],
                    },
                  },
                ),
              );
            },
          ),
        );
      addTearDown(dio.close);

      final repository = RecitationRepository(
        apiClient: ApiClient(
          secureStorage: const FlutterSecureStorage(),
          dio: dio,
        ),
      );

      final result = await repository.check(
        ayahId: 'SUR-001-1',
        transcribedText: 'قل الله احد',
      );

      expect(captured.method, 'POST');
      expect(captured.path, '/recitation/check');
      expect(captured.data, {
        'ayah_id': 'SUR-001-1',
        'transcribed_text': 'قل الله احد',
      });
      expect(result.overallCorrect, isFalse);
      expect(result.similarityScore, 0.75);
      expect(result.words, hasLength(4));
      expect(result.words[0].isCorrect, isTrue);
      expect(result.words[1].status, RecitationWordStatus.missing);
      expect(result.words[3].actual, 'واحد');
    },
  );
}
