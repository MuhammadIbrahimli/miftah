import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/feedback/audio_volume_binding.dart';
import 'package:miftah/core/feedback/sound_preferences.dart';

void main() {
  group('SoundPreferences volume', () {
    test('InMemorySoundPreferences сохраняет enabled и volume', () async {
      final prefs = InMemorySoundPreferences();

      expect(await prefs.isEnabled(), isTrue);
      expect(await prefs.volume(), kDefaultSoundVolume);

      await prefs.setEnabled(false);
      await prefs.setVolume(0.4);

      expect(await prefs.isEnabled(), isFalse);
      expect(await prefs.volume(), 0.4);
    });

    test('InMemorySoundPreferences clamp громкости', () async {
      final prefs = InMemorySoundPreferences();

      await prefs.setVolume(1.5);
      expect(await prefs.volume(), 1.0);

      await prefs.setVolume(-0.2);
      expect(await prefs.volume(), 0.0);
    });

    test('ритм (дафф) выключен по умолчанию', () async {
      final prefs = InMemorySoundPreferences();

      expect(await prefs.isRhythmEnabled(), isFalse);

      await prefs.setRhythmEnabled(true);
      expect(await prefs.isRhythmEnabled(), isTrue);

      await prefs.setRhythmEnabled(false);
      expect(await prefs.isRhythmEnabled(), isFalse);
    });
  });

  group('effectiveSoundVolume', () {
    test('выключает звук при enabled=false', () {
      expect(effectiveSoundVolume(enabled: false, volume: 0.8), 0);
    });

    test('ограничивает громкость диапазоном 0–1', () {
      expect(effectiveSoundVolume(enabled: true, volume: 1.2), 1.0);
    });

    test('ритм-ассет не подключён', () {
      expect(kRhythmAssetAvailable, isFalse);
    });
  });
}

/// In-memory реализация для unit-тестов.
class InMemorySoundPreferences implements SoundPreferences {
  bool _enabled = true;
  double _volume = kDefaultSoundVolume;
  bool _rhythmEnabled = false;

  @override
  Future<bool> isEnabled() async => _enabled;

  @override
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
  }

  @override
  Future<double> volume() async => _volume;

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
  }

  @override
  Future<bool> isRhythmEnabled() async => _rhythmEnabled;

  @override
  Future<void> setRhythmEnabled(bool enabled) async {
    _rhythmEnabled = enabled;
  }
}
