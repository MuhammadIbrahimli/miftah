import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/connectivity.dart';
import 'parent_repository.dart';

part 'usage_sync_service.g.dart';

/// Сбрасывает очередь usage-сессий при старте и восстановлении сети.
class UsageSyncService {
  UsageSyncService({required this.repository, required this.connectivity});

  final ParentRepository repository;
  final ConnectivityService connectivity;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  void start() {
    unawaited(repository.flushPendingUsageSessions());
    _subscription?.cancel();
    _subscription = connectivity.onConnectivityChanged.listen((results) {
      if (ConnectivityService.hasConnection(results)) {
        unawaited(repository.flushPendingUsageSessions());
      }
    });
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}

@Riverpod(keepAlive: true)
UsageSyncService usageSyncService(UsageSyncServiceRef ref) {
  final service = UsageSyncService(
    repository: ref.watch(parentRepositoryProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
  service.start();
  ref.onDispose(service.dispose);
  return service;
}
