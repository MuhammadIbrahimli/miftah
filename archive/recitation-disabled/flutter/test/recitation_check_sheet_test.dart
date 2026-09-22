import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/recitation/data/on_device_whisper_service.dart';
import 'package:miftah/features/recitation/data/quran_model_manager.dart';
import 'package:miftah/features/recitation/data/recitation_audio_recorder.dart';
import 'package:miftah/features/recitation/data/recitation_providers.dart';
import 'package:miftah/features/recitation/data/recitation_repository.dart';
import 'package:miftah/features/recitation/domain/models/recitation_check_result.dart';
import 'package:miftah/features/recitation/domain/models/recitation_word.dart';
import 'package:miftah/features/recitation/presentation/recitation_check_sheet.dart';
import 'package:miftah/features/recitation/presentation/widgets/recitation_highlighted_text.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  testWidgets('RecitationCheckSheet показывает подсветку после записи', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
          quranModelManagerProvider.overrideWithValue(_FakeModelManager()),
          recitationAudioRecorderProvider.overrideWithValue(_FakeRecorder()),
          onDeviceWhisperServiceProvider.overrideWithValue(
            OnDeviceWhisperService(
              modelManager: _FakeModelManager(),
              transcriber: ({required audioPath, required modelPath}) async =>
                  'قل هو الله احد',
            ),
          ),
          recitationRepositoryProvider.overrideWithValue(_FakeRepository()),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: RecitationCheckSheet(ayahId: 'SUR-001-1', ayahNumber: 1),
          ),
        ),
      ),
    );

    expect(find.text('Проверка чтения · аят 1'), findsOneWidget);
    await tester.tap(find.text('Начать чтение'));
    await tester.pump();
    expect(find.text('Стоп'), findsOneWidget);

    await tester.tap(find.text('Стоп'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Молодец! Всё верно'), findsOneWidget);
    expect(find.byType(RecitationHighlightedText), findsOneWidget);
    expect(find.text('قُلْ'), findsOneWidget);
  });
}

class _FakeModelManager extends QuranModelManager {
  _FakeModelManager()
    : super(
        apiClient: ApiClient(secureStorage: const FlutterSecureStorage()),
        minModelBytes: 1,
      );

  @override
  Future<bool> isModelDownloaded() async => true;

  @override
  Future<String> localModelPath() async => '/tmp/model.bin';
}

class _FakeRecorder extends RecitationAudioRecorder {
  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<String> start() async => '/tmp/recitation.wav';

  @override
  Future<String?> stop() async => '/tmp/recitation.wav';

  @override
  Future<void> cancel() async {}
}

class _FakeRepository extends RecitationRepository {
  _FakeRepository()
    : super(apiClient: ApiClient(secureStorage: const FlutterSecureStorage()));

  @override
  Future<RecitationCheckResult> check({
    required String ayahId,
    required String transcribedText,
  }) async {
    return const RecitationCheckResult(
      overallCorrect: true,
      similarityScore: 1,
      words: [
        RecitationWord(
          position: 0,
          expected: 'قُلْ',
          status: RecitationWordStatus.correct,
        ),
      ],
    );
  }
}
