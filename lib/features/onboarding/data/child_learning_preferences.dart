import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/providers.dart';

/// Ключ предпочитаемого модуля для профиля ребёнка.
String preferredModuleStorageKey(String childId) => 'preferred_module_$childId';

/// Ключ флага закрытия баннера возрастной группы.
String ageBannerDismissedStorageKey(String childId) =>
    'age_banner_dismissed_$childId';

/// Ключ локального дня, когда показали карточку «покажи маме и папе».
String parentShareCardShownDayStorageKey(String childId) =>
    'parent_share_card_shown_day_$childId';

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

  /// Запоминает показ вечерней карточки в локальный день [now].
  Future<void> markParentShareCardShown(String childId, {DateTime? now});

  /// Показывали ли карточку «покажи маме и папе» сегодня.
  Future<bool> wasParentShareCardShownToday(String childId, {DateTime? now});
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

  @override
  Future<void> markParentShareCardShown(String childId, {DateTime? now}) {
    return _storage.write(
      key: parentShareCardShownDayStorageKey(childId),
      value: localDayKey(now ?? DateTime.now()),
    );
  }

  @override
  Future<bool> wasParentShareCardShownToday(
    String childId, {
    DateTime? now,
  }) async {
    final stored = await _storage.read(
      key: parentShareCardShownDayStorageKey(childId),
    );
    return stored == localDayKey(now ?? DateTime.now());
  }
}

/// Ключ локальной календарной даты `YYYY-MM-DD`.
String localDayKey(DateTime value) {
  final local = value.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Провайдер локальных настроек обучения.
final childLearningPreferencesProvider = Provider<ChildLearningPreferences>((
  ref,
) {
  return SecureChildLearningPreferences(ref.watch(secureStorageProvider));
});
