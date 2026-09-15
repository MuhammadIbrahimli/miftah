import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_client.dart';

part 'providers.g.dart';

/// Провайдер защищённого хранилища (токен и др.).
@Riverpod(keepAlive: true)
FlutterSecureStorage secureStorage(SecureStorageRef ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: true),
  );
}

/// Провайдер HTTP-клиента приложения.
@Riverpod(keepAlive: true)
ApiClient apiClient(ApiClientRef ref) {
  return ApiClient(secureStorage: ref.watch(secureStorageProvider));
}
