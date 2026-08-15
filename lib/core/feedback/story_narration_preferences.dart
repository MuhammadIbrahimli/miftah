import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/providers.dart';

/// Ключ видимости озвучки историй в secure storage.
const kStoryNarrationVisibleStorageKey = 'story_narration_visible';

/// Хранилище настройки «Озвучка историй видна/скрыта».
abstract interface class StoryNarrationPreferences {
  /// Возвращает `true`, если плеер озвучки показан (по умолчанию — да).
  Future<bool> isVisible();

  /// Сохраняет видимость плеера озвучки.
  Future<void> setVisible(bool visible);
}

/// Реализация [StoryNarrationPreferences] поверх [FlutterSecureStorage].
class SecureStoryNarrationPreferences implements StoryNarrationPreferences {
  /// Создаёт хранилище настройки озвучки историй.
  const SecureStoryNarrationPreferences(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> isVisible() async {
    final value = await _storage.read(key: kStoryNarrationVisibleStorageKey);
    if (value == null) {
      return true;
    }
    return value != 'false';
  }

  @override
  Future<void> setVisible(bool visible) {
    return _storage.write(
      key: kStoryNarrationVisibleStorageKey,
      value: visible ? 'true' : 'false',
    );
  }
}

/// Провайдер хранилища настройки озвучки историй.
final storyNarrationPreferencesProvider = Provider<StoryNarrationPreferences>((
  ref,
) {
  return SecureStoryNarrationPreferences(ref.watch(secureStorageProvider));
});

/// Текущее состояние видимости озвучки историй (по умолчанию видна).
class StoryNarrationVisibleNotifier extends Notifier<bool> {
  @override
  bool build() {
    Future<void>.microtask(_load);
    return true;
  }

  Future<void> _load() async {
    try {
      final visible = await ref
          .read(storyNarrationPreferencesProvider)
          .isVisible();
      state = visible;
    } on Object {
      // В тестах / без платформенного канала оставляем значение по умолчанию.
    }
  }

  /// Показывает или скрывает плеер озвучки и сохраняет выбор.
  Future<void> setVisible(bool visible) async {
    state = visible;
    try {
      await ref.read(storyNarrationPreferencesProvider).setVisible(visible);
    } on Object {
      // Игнорируем сбои записи в тестах.
    }
  }
}

/// Провайдер видимости озвучки историй.
final storyNarrationVisibleProvider =
    NotifierProvider<StoryNarrationVisibleNotifier, bool>(
      StoryNarrationVisibleNotifier.new,
    );
