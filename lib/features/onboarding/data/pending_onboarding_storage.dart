import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/providers.dart';

const _pendingOnboardingKey = 'pending_onboarding_quiz';

/// Данные квиза, ожидающие создания профиля после авторизации.
class PendingOnboardingData {
  /// Создаёт отложенные данные квиза.
  const PendingOnboardingData({
    required this.name,
    required this.ageGroup,
    required this.avatarId,
    this.preferredModule,
  });

  /// Имя ребёнка.
  final String name;

  /// Возрастная группа.
  final String ageGroup;

  /// Id аватара из каталога.
  final String avatarId;

  /// Предпочитаемый модуль.
  final String? preferredModule;

  Map<String, dynamic> toJson() => {
    'name': name,
    'age_group': ageGroup,
    'avatar_id': avatarId,
    if (preferredModule != null) 'preferred_module': preferredModule,
  };

  /// Десериализация из JSON.
  factory PendingOnboardingData.fromJson(Map<String, dynamic> json) {
    return PendingOnboardingData(
      name: json['name'] as String,
      ageGroup: json['age_group'] as String,
      avatarId: json['avatar_id'] as String? ?? 'boy_1',
      preferredModule: json['preferred_module'] as String?,
    );
  }
}

/// Хранилище отложенного onboarding-квиза.
abstract interface class PendingOnboardingStorage {
  /// Сохраняет данные квиза до авторизации.
  Future<void> save(PendingOnboardingData data);

  /// Читает сохранённые данные или `null`.
  Future<PendingOnboardingData?> read();

  /// Удаляет отложенные данные.
  Future<void> clear();
}

/// Реализация на [FlutterSecureStorage].
class SecurePendingOnboardingStorage implements PendingOnboardingStorage {
  /// Создаёт хранилище.
  const SecurePendingOnboardingStorage(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<void> save(PendingOnboardingData data) {
    return _storage.write(
      key: _pendingOnboardingKey,
      value: jsonEncode(data.toJson()),
    );
  }

  @override
  Future<PendingOnboardingData?> read() async {
    final raw = await _storage.read(key: _pendingOnboardingKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    return PendingOnboardingData.fromJson(decoded);
  }

  @override
  Future<void> clear() {
    return _storage.delete(key: _pendingOnboardingKey);
  }
}

/// Провайдер хранилища отложенного квиза.
final pendingOnboardingStorageProvider = Provider<PendingOnboardingStorage>((
  ref,
) {
  return SecurePendingOnboardingStorage(ref.watch(secureStorageProvider));
});
