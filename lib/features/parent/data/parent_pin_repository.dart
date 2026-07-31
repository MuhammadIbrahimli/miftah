import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/providers.dart';

part 'parent_pin_repository.g.dart';

/// Ключ PIN-кода родителя в secure storage.
const String kParentPinStorageKey = 'parent_pin';

/// Локальное хранилище 4-значного PIN родительского кабинета (MVP).
class ParentPinRepository {
  /// Создаёт репозиторий поверх [secureStorage].
  ParentPinRepository({required this.secureStorage});

  /// Защищённое хранилище устройства.
  final FlutterSecureStorage secureStorage;

  /// Сохраняет PIN-код родителя.
  Future<void> savePin(String pin) async {
    await secureStorage.write(key: kParentPinStorageKey, value: pin);
  }

  /// Возвращает сохранённый PIN или `null`, если ещё не задан.
  Future<String?> getPin() async {
    final pin = await secureStorage.read(key: kParentPinStorageKey);
    if (pin == null || pin.isEmpty) {
      return null;
    }
    return pin;
  }

  /// Проверяет введённый [pin] против сохранённого значения.
  Future<bool> verifyPin(String pin) async {
    final stored = await getPin();
    return stored != null && stored == pin;
  }

  /// Удаляет сохранённый PIN (например, при выходе из аккаунта).
  Future<void> clearPin() async {
    await secureStorage.delete(key: kParentPinStorageKey);
  }
}

/// Провайдер [ParentPinRepository].
@Riverpod(keepAlive: true)
ParentPinRepository parentPinRepository(ParentPinRepositoryRef ref) {
  return ParentPinRepository(secureStorage: ref.watch(secureStorageProvider));
}
