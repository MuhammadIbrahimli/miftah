import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/connectivity.dart';
import 'progress_repository.dart';

part 'progress_sync.g.dart';

/// Слушает сеть и сбрасывает офлайн-очередь прогресса на сервер.
class ProgressSyncService {
  /// Создаёт сервис синхронизации.
  ProgressSyncService({required this.repository, required this.connectivity});

  /// Репозиторий прогресса с очередью.
  final ProgressRepository repository;

  /// Сервис connectivity_plus.
  final ConnectivityService connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Запускает слушатель сети и сразу пробует flush.
  void start() {
    unawaited(repository.flushPendingProgress());

    _subscription?.cancel();
    _subscription = connectivity.onConnectivityChanged.listen((results) {
      if (ConnectivityService.hasConnection(results)) {
        unawaited(repository.flushPendingProgress());
      }
    });
  }

  /// Останавливает слушатель.
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}

/// Провайдер [ProgressSyncService] — стартует при первом чтении.
@Riverpod(keepAlive: true)
ProgressSyncService progressSyncService(ProgressSyncServiceRef ref) {
  final service = ProgressSyncService(
    repository: ref.watch(progressRepositoryProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
  service.start();
  ref.onDispose(service.dispose);
  return service;
}
