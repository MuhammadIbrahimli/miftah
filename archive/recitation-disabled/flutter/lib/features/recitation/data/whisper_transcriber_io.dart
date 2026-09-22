import 'whisper_isolate.dart';

/// Инференс whisper.cpp по локальному ggml-файлу (Android / iOS).
Future<String> defaultWhisperTranscriber({
  required String audioPath,
  required String modelPath,
}) {
  return WhisperIsolateHost.instance.transcribe(
    audioPath: audioPath,
    modelPath: modelPath,
  );
}

/// Заранее грузит модель в долгоживущий изолят (без распознавания).
Future<void> warmupWhisperModel(String modelPath) {
  return WhisperIsolateHost.instance.ensureLoaded(modelPath);
}

/// Выгружает модель при закрытии приложения, не при уходе с экрана записи.
Future<void> shutdownWhisperIsolate() {
  return WhisperIsolateHost.instance.shutdown();
}
