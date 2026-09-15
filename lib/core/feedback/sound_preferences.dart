import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/providers.dart';

/// Ключ настройки UI-звуков в secure storage.
const kSoundEnabledStorageKey = 'ui_sound_enabled';

/// Ключ громкости UI- и урок-звуков в secure storage.
const kSoundVolumeStorageKey = 'ui_sound_volume';

/// Ключ тумблера «Ритм (дафф)» — выключен по умолчанию, без ассета это no-op.
const kRhythmEnabledStorageKey = 'ui_rhythm_enabled';

/// Громкость по умолчанию (0.0–1.0).
const kDefaultSoundVolume = 1.0;

/// Перкуссия «дафф» не подключена: нет готового ассета, музыку не генерируем.
const kRhythmAssetAvailable = false;

/// Хранилище настройки «Звук вкл/выкл» и громкости.
abstract interface class SoundPreferences {
  /// Возвращает `true`, если UI-звуки включены (по умолчанию — да).
  Future<bool> isEnabled();

  /// Сохраняет состояние UI-звуков.
  Future<void> setEnabled(bool enabled);

  /// Возвращает громкость 0.0–1.0 (по умолчанию [kDefaultSoundVolume]).
  Future<double> volume();

  /// Сохраняет громкость 0.0–1.0.
  Future<void> setVolume(double volume);

  /// Возвращает `true`, если родитель включил «Ритм (дафф)» (по умолчанию — нет).
  Future<bool> isRhythmEnabled();

  /// Сохраняет тумблер «Ритм (дафф)».
  Future<void> setRhythmEnabled(bool enabled);
}

/// Реализация [SoundPreferences] поверх [FlutterSecureStorage].
class SecureSoundPreferences implements SoundPreferences {
  /// Создаёт хранилище настройки звука.
  const SecureSoundPreferences(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> isEnabled() async {
    final value = await _storage.read(key: kSoundEnabledStorageKey);
    if (value == null) {
      return true;
    }
    return value != 'false';
  }

  @override
  Future<void> setEnabled(bool enabled) {
    return _storage.write(
      key: kSoundEnabledStorageKey,
      value: enabled ? 'true' : 'false',
    );
  }

  @override
  Future<double> volume() async {
    final value = await _storage.read(key: kSoundVolumeStorageKey);
    if (value == null) {
      return kDefaultSoundVolume;
    }
    final parsed = double.tryParse(value);
    if (parsed == null) {
      return kDefaultSoundVolume;
    }
    return parsed.clamp(0.0, 1.0);
  }

  @override
  Future<void> setVolume(double volume) {
    final clamped = volume.clamp(0.0, 1.0);
    return _storage.write(
      key: kSoundVolumeStorageKey,
      value: clamped.toStringAsFixed(2),
    );
  }

  @override
  Future<bool> isRhythmEnabled() async {
    final value = await _storage.read(key: kRhythmEnabledStorageKey);
    if (value == null) {
      return false;
    }
    return value == 'true';
  }

  @override
  Future<void> setRhythmEnabled(bool enabled) {
    return _storage.write(
      key: kRhythmEnabledStorageKey,
      value: enabled ? 'true' : 'false',
    );
  }
}

/// Провайдер хранилища настройки звука.
final soundPreferencesProvider = Provider<SoundPreferences>((ref) {
  return SecureSoundPreferences(ref.watch(secureStorageProvider));
});

/// Текущее состояние «Звук вкл/выкл» (по умолчанию включён).
class SoundEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    Future<void>.microtask(_load);
    return true;
  }

  Future<void> _load() async {
    try {
      final enabled = await ref.read(soundPreferencesProvider).isEnabled();
      state = enabled;
    } on Object {
      // В тестах / без платформенного канала оставляем значение по умолчанию.
    }
  }

  /// Включает или выключает UI-звуки и сохраняет выбор.
  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    try {
      await ref.read(soundPreferencesProvider).setEnabled(enabled);
    } on Object {
      // Игнорируем сбои записи в тестах.
    }
  }
}

/// Провайдер настройки UI-звуков.
final soundEnabledProvider = NotifierProvider<SoundEnabledNotifier, bool>(
  SoundEnabledNotifier.new,
);

/// Текущая громкость UI- и урок-звуков (0.0–1.0).
class SoundVolumeNotifier extends Notifier<double> {
  @override
  double build() {
    Future<void>.microtask(_load);
    return kDefaultSoundVolume;
  }

  Future<void> _load() async {
    try {
      final volume = await ref.read(soundPreferencesProvider).volume();
      state = volume;
    } on Object {
      // В тестах / без платформенного канала оставляем значение по умолчанию.
    }
  }

  /// Устанавливает громкость и сохраняет выбор.
  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    state = clamped;
    try {
      await ref.read(soundPreferencesProvider).setVolume(clamped);
    } on Object {
      // Игнорируем сбои записи в тестах.
    }
  }
}

/// Провайдер громкости звуков.
final soundVolumeProvider = NotifierProvider<SoundVolumeNotifier, double>(
  SoundVolumeNotifier.new,
);

/// Тумблер «Ритм (дафф)» — выключен по умолчанию, без ассета ничего не играет.
class RhythmEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    Future<void>.microtask(_load);
    return false;
  }

  Future<void> _load() async {
    try {
      final enabled = await ref
          .read(soundPreferencesProvider)
          .isRhythmEnabled();
      state = enabled;
    } on Object {
      // В тестах / без платформенного канала оставляем выключенным.
    }
  }

  /// Сохраняет выбор родителя. Воспроизведение — no-op, пока нет ассета.
  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    try {
      await ref.read(soundPreferencesProvider).setRhythmEnabled(enabled);
    } on Object {
      // Игнорируем сбои записи в тестах.
    }
  }
}

/// Провайдер тумблера «Ритм (дафф)».
final rhythmEnabledProvider = NotifierProvider<RhythmEnabledNotifier, bool>(
  RhythmEnabledNotifier.new,
);
