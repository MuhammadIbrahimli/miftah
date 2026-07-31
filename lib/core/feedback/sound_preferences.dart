import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/providers.dart';

/// Ключ настройки UI-звуков в secure storage.
const kSoundEnabledStorageKey = 'ui_sound_enabled';

/// Хранилище настройки «Звук вкл/выкл».
abstract interface class SoundPreferences {
  /// Возвращает `true`, если UI-звуки включены (по умолчанию — да).
  Future<bool> isEnabled();

  /// Сохраняет состояние UI-звуков.
  Future<void> setEnabled(bool enabled);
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
final soundEnabledProvider =
    NotifierProvider<SoundEnabledNotifier, bool>(SoundEnabledNotifier.new);
