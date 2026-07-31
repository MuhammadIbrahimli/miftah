import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/providers.dart';

/// Ключ, отмечающий завершённый onboarding.
const kHasSeenOnboardingKey = 'has_seen_onboarding';

/// Хранилище состояния первого запуска.
abstract interface class OnboardingPreferences {
  /// Возвращает `true`, если пользователь уже завершил onboarding.
  Future<bool> hasSeenOnboarding();

  /// Запоминает, что onboarding больше показывать не нужно.
  Future<void> markOnboardingSeen();
}

/// Реализация состояния первого запуска поверх защищённого хранилища.
class SecureOnboardingPreferences implements OnboardingPreferences {
  /// Создаёт хранилище первого запуска.
  const SecureOnboardingPreferences(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<bool> hasSeenOnboarding() async {
    return await _storage.read(key: kHasSeenOnboardingKey) == 'true';
  }

  @override
  Future<void> markOnboardingSeen() {
    return _storage.write(key: kHasSeenOnboardingKey, value: 'true');
  }
}

/// Провайдер состояния первого запуска.
final onboardingPreferencesProvider = Provider<OnboardingPreferences>((ref) {
  return SecureOnboardingPreferences(ref.watch(secureStorageProvider));
});
