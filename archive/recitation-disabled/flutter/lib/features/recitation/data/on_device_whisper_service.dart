import 'whisper_transcriber_stub.dart'
    if (dart.library.io) 'whisper_transcriber_io.dart';

import '../domain/recitation_exceptions.dart';
import 'quran_model_manager.dart';

/// Локальный инференс Whisper.cpp по готовому аудиофайлу.
typedef WhisperFileTranscriber =
    Future<String> Function({
      required String audioPath,
      required String modelPath,
    });

/// Сервис распознавания арабской речи на устройстве (whisper.cpp / ggml).
///
/// Аудио на сервер не уходит: инференс идёт по локальному файлу модели
/// `areaz/whisper-small-for-quran`, скачанному [QuranModelManager].
class OnDeviceWhisperService {
  /// Создаёт сервис.
  ///
  /// [transcriber] подменяется в тестах; в приложении — whisper.cpp.
  OnDeviceWhisperService({
    required this.modelManager,
    WhisperFileTranscriber? transcriber,
  }) : _transcriber = transcriber ?? defaultWhisperTranscriber,
       _usesNativeEngine = transcriber == null;

  /// Менеджер локального файла модели.
  final QuranModelManager modelManager;

  final WhisperFileTranscriber _transcriber;
  final bool _usesNativeEngine;

  /// Распознаёт арабский текст из локального аудио (WAV 16 kHz).
  Future<String> transcribe(String audioPath) => transcribeFile(audioPath);

  /// То же, что [transcribe]; оставлено для существующего кода.
  Future<String> transcribeFile(String audioPath) async {
    if (audioPath.trim().isEmpty) {
      throw const RecitationException(RecitationFailureKind.emptyTranscript);
    }

    final modelPath = await modelManager.localModelPath();
    try {
      final text = (await _transcriber(
        audioPath: audioPath,
        modelPath: modelPath,
      )).trim();
      if (text.isEmpty) {
        throw const RecitationException(RecitationFailureKind.emptyTranscript);
      }
      return text;
    } on RecitationException {
      rethrow;
    } on Object {
      throw const RecitationException(RecitationFailureKind.inference);
    }
  }

  /// Грузит ggml-модель в фоне, если файл уже скачан.
  ///
  /// Не выгружает модель при уходе с экрана записи. Ошибки глотаются:
  /// первая транскрипция повторит загрузку.
  Future<void> warmup() async {
    if (!_usesNativeEngine) {
      return;
    }
    try {
      if (!await modelManager.isModelDownloaded()) {
        return;
      }
      await warmupWhisperModel(await modelManager.localModelPath());
    } on Object {
      // Прогрев необязателен: transcribe загрузит модель сам.
    }
  }
}
