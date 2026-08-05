import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/providers.dart';

/// Ключ предпочитаемого модуля для профиля ребёнка.
String preferredModuleStorageKey(String childId) =>
    'preferred_module_$childId';

/// Ключ флага закрытия баннера возрастной группы.
String ageBannerDismissedStorageKey(String childId) =>
    'age_banner_dismissed_$childId';

/// Локальные настройки обучения, связанные с onboarding-квизом.
abstract interface class ChildLearningPreferences {
  /// Сохраняет предпочитаемый модуль для [childId].
  Future<void> savePreferredModule(String childId, String? moduleId);

  /// Возвращает предпочитаемый модуль или `null`.
  Future<String?> readPreferredModule(String childId);

  /// Запоминает, что баннер возраста для [childId] закрыт.
  Future<void> dismissAgeBanner(String childId);

  /// Был ли закрыт баннер возраста для [childId].
  Future<bool> isAgeBannerDismissed(String childId);
}

/// Реализация на [FlutterSecureStorage].
class SecureChildLearningPreferences implements ChildLearningPreferences {
  /// Создаёт хранилище.
  const SecureChildLearningPreferences(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<void> savePreferredModule(String childId, String? moduleId) {
    final key = preferredModuleStorageKey(childId);
    if (moduleId == null || moduleId.isEmpty) {
      return _storage.delete(key: key);
    }
    return _storage.write(key: key, value: moduleId);
  }

  @override
  Future<String?> readPreferredModule(String childId) {
    return _storage.read(key: preferredModuleStorageKey(childId));
  }

  @override
  Future<void> dismissAgeBanner(String childId) {
    return _storage.write(
      key: ageBannerDismissedStorageKey(childId),
      value: 'true',
    );
  }

  @override
  Future<bool> isAgeBannerDismissed(String childId) async {
    return await _storage.read(key: ageBannerDismissedStorageKey(childId)) ==
        'true';
  }
}

/// Провайдер локальных настроек обучения.
final childLearningPreferencesProvider = Provider<ChildLearningPreferences>((
  ref,
) {
  return SecureChildLearningPreferences(ref.watch(secureStorageProvider));
});
