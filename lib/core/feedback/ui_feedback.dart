import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'sound_preferences.dart';
import 'audio_volume_binding.dart';

/// Ассеты коротких UI-звуков.
abstract final class UiSoundAssets {
  /// Короткий клик кнопки.
  static const click = 'assets/sounds/ui_click.wav';

  /// Мягкий «дзынь» правильного ответа.
  static const correct = 'assets/sounds/ui_correct.wav';

  /// Торжественный звук завершения урока / бейджа.
  static const success = 'assets/sounds/ui_success.wav';
}

/// Тактильная и звуковая обратная связь для UI.
class UiFeedback {
  /// Создаёт сервис поверх [AudioPlayer] (переиспользуем just_audio).
  UiFeedback({
    AudioPlayer? player,
    this.soundEnabled = true,
    this.volume = kDefaultSoundVolume,
  }) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  /// Учитывается при воспроизведении UI-звуков.
  bool soundEnabled;

  /// Громкость UI-звуков (0.0–1.0).
  double volume;

  bool _disposed = false;

  /// Лёгкий отклик + клик (кнопки [AppButton]).
  Future<void> buttonTap() async {
    await HapticFeedback.lightImpact();
    await _play(UiSoundAssets.click);
  }

  /// Выбор ответа в квизе: при правильном — «дзынь»; при ошибке — без баззера.
  Future<void> quizAnswerSelected({required bool isCorrect}) async {
    if (isCorrect) {
      await HapticFeedback.lightImpact();
      await _play(UiSoundAssets.correct);
      return;
    }
    await quizAnswerWrong();
  }

  /// Неверный ответ: лёгкий haptic, без fail-jingle и без гармонии.
  Future<void> quizAnswerWrong() async {
    await HapticFeedback.lightImpact();
  }

  /// Заглушка озвучки вопроса квиза, если нет `question_audio` и TTS.
  ///
  /// Короткий UI-клик; аяты через TTS не произносим.
  Future<void> questionPrompt() async {
    await _play(UiSoundAssets.click);
  }

  /// Переход между главами / блоками истории.
  Future<void> storyChapterChanged() async {
    await HapticFeedback.lightImpact();
  }

  /// Завершение урока или получение бейджа (вместе с конфетти).
  Future<void> celebrate() async {
    await HapticFeedback.mediumImpact();
    await _play(UiSoundAssets.success);
  }

  Future<void> _play(String asset) async {
    if (!soundEnabled || _disposed) {
      return;
    }
    try {
      await _player.stop();
      await _player.setAsset(asset);
      await _player.setVolume(
        effectiveSoundVolume(enabled: soundEnabled, volume: volume),
      );
      await _player.play();
    } on Object {
      // Платформенный канал / ассеты могут быть недоступны в тестах.
    }
  }

  /// Освобождает плеер.
  Future<void> dispose() async {
    _disposed = true;
    await _player.dispose();
  }
}

/// Провайдер [UiFeedback]; синхронизирует звук и громкость с провайдерами.
final uiFeedbackProvider = Provider<UiFeedback>((ref) {
  final feedback = UiFeedback(
    soundEnabled: ref.read(soundEnabledProvider),
    volume: ref.read(soundVolumeProvider),
  );
  ref.listen<bool>(soundEnabledProvider, (_, enabled) {
    feedback.soundEnabled = enabled;
  });
  ref.listen<double>(soundVolumeProvider, (_, volume) {
    feedback.volume = volume;
  });
  ref.onDispose(feedback.dispose);
  return feedback;
});

/// Доступ к [UiFeedback] из виджетов без [WidgetRef] (диалоги и т.п.).
UiFeedback? uiFeedbackOf(BuildContext context) {
  try {
    return ProviderScope.containerOf(
      context,
      listen: false,
    ).read(uiFeedbackProvider);
  } on Object {
    return null;
  }
}
