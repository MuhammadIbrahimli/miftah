import '../domain/recitation_exceptions.dart';

/// Заглушка инференса для web и платформ без whisper.cpp.
Future<String> defaultWhisperTranscriber({
  required String audioPath,
  required String modelPath,
}) {
  throw const RecitationException(RecitationFailureKind.inference);
}

/// На web модель не грузится.
Future<void> warmupWhisperModel(String modelPath) async {}

/// На web нечего выгружать.
Future<void> shutdownWhisperIsolate() async {}
