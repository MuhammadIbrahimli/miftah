import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'sound_preferences.dart';

/// Подписывает [player] на [soundVolumeProvider].
///
/// Вызывать из `initState` — использует [WidgetRef.listenManual],
/// который безопасен вне `build`.
void bindAudioPlayerVolume(WidgetRef ref, AudioPlayer player) {
  Future<void> apply(double volume) async {
    try {
      await player.setVolume(volume.clamp(0.0, 1.0));
    } on Object {
      // Платформа / тесты.
    }
  }

  unawaited(apply(ref.read(soundVolumeProvider)));
  ref.listenManual<double>(soundVolumeProvider, (_, volume) {
    unawaited(apply(volume));
  });
}

/// Эффективная громкость с учётом флага «звук вкл/выкл».
double effectiveSoundVolume({required bool enabled, required double volume}) {
  if (!enabled) {
    return 0;
  }
  return volume.clamp(0.0, 1.0);
}
