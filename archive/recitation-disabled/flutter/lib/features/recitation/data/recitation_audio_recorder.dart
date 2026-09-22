import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../domain/recitation_exceptions.dart';

/// Запись с микрофона в WAV 16 kHz mono — формат whisper.cpp.
class RecitationAudioRecorder {
  /// Создаёт рекордер.
  ///
  /// [recorder] и [tempDirectory] подменяются в тестах.
  RecitationAudioRecorder({
    AudioRecorder? recorder,
    Future<Directory> Function()? tempDirectory,
  }) : _recorder = recorder,
       _tempDirectory = tempDirectory ?? getTemporaryDirectory;

  AudioRecorder? _recorder;
  final Future<Directory> Function() _tempDirectory;

  AudioRecorder get _audioRecorder => _recorder ??= AudioRecorder();

  /// `true`, если платформа умеет локальную запись (не web).
  bool get isSupported => !kIsWeb;

  /// Запрашивает разрешение на микрофон.
  Future<bool> hasPermission() {
    if (kIsWeb) {
      return Future<bool>.value(false);
    }
    return _audioRecorder.hasPermission();
  }

  /// Начинает запись во временный WAV-файл.
  Future<String> start() async {
    if (!await hasPermission()) {
      throw const RecitationException(RecitationFailureKind.permissionDenied);
    }

    final dir = await _tempDirectory();
    await dir.create(recursive: true);
    final path =
        '${dir.path}/recitation_${DateTime.now().millisecondsSinceEpoch}.wav';

    await _audioRecorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: path,
    );
    return path;
  }

  /// Останавливает запись и возвращает путь к файлу.
  Future<String?> stop() => _audioRecorder.stop();

  /// Прерывает запись без сохранения результата.
  Future<void> cancel() async {
    if (await _audioRecorder.isRecording()) {
      final path = await _audioRecorder.stop();
      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      }
    }
  }

  /// Освобождает нативный рекордер.
  Future<void> dispose() async {
    final recorder = _recorder;
    if (recorder != null) {
      await recorder.dispose();
    }
  }
}
