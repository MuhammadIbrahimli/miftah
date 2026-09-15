import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/network/providers.dart';
import 'on_device_whisper_service.dart';
import 'quran_model_manager.dart';
import 'recitation_audio_recorder.dart';
import 'recitation_repository.dart';
import 'whisper_transcriber_stub.dart'
    if (dart.library.io) 'whisper_transcriber_io.dart';

part 'recitation_providers.g.dart';

/// Провайдер [QuranModelManager].
@Riverpod(keepAlive: true)
QuranModelManager quranModelManager(QuranModelManagerRef ref) {
  return QuranModelManager(
    apiClient: ref.watch(apiClientProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
}

/// Провайдер [OnDeviceWhisperService].
@Riverpod(keepAlive: true)
OnDeviceWhisperService onDeviceWhisperService(OnDeviceWhisperServiceRef ref) {
  ref.onDispose(() {
    unawaited(shutdownWhisperIsolate());
  });
  return OnDeviceWhisperService(
    modelManager: ref.watch(quranModelManagerProvider),
  );
}

/// Провайдер [RecitationRepository].
@Riverpod(keepAlive: true)
RecitationRepository recitationRepository(RecitationRepositoryRef ref) {
  return RecitationRepository(apiClient: ref.watch(apiClientProvider));
}

/// Провайдер [RecitationAudioRecorder].
@Riverpod(keepAlive: true)
RecitationAudioRecorder recitationAudioRecorder(
  RecitationAudioRecorderRef ref,
) {
  return RecitationAudioRecorder();
}
