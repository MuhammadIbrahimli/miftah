import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/clock.dart';
import '../domain/models/parent_dashboard.dart';
import '../domain/time_limit.dart';
import 'parent_repository.dart';

/// Снимок учёта времени ребёнка за сегодня.
class ChildScreenTimeSnapshot {
  /// Создаёт снимок.
  const ChildScreenTimeSnapshot({
    required this.usedSeconds,
    required this.limitMinutes,
    required this.isBlocked,
    required this.shouldWarn,
    required this.remainingSeconds,
  });

  /// Пустой снимок без лимита.
  const ChildScreenTimeSnapshot.empty()
    : usedSeconds = 0,
      limitMinutes = null,
      isBlocked = false,
      shouldWarn = false,
      remainingSeconds = null;

  /// Секунды, уже проведённые сегодня.
  final int usedSeconds;

  /// Дневной лимит в минутах или `null`, если выключен.
  final int? limitMinutes;

  /// Лимит исчерпан.
  final bool isBlocked;

  /// Нужно показать предупреждение «осталось 5 минут».
  final bool shouldWarn;

  /// Остаток в секундах; `null`, если лимита нет.
  final int? remainingSeconds;
}

/// Считает foreground-время детского режима и синхронизирует сессию.
class ChildScreenTimeController extends ChangeNotifier
    with WidgetsBindingObserver {
  /// Создаёт контроллер для [childId].
  ChildScreenTimeController({
    required this.childId,
    required this.repository,
    required this.clock,
    this.tickInterval = const Duration(seconds: 15),
    this.observeLifecycle = true,
    String Function()? sessionIdFactory,
  }) : _sessionIdFactory =
           sessionIdFactory ?? (() => newUsageSessionId(clock.now()));

  /// Профиль ребёнка.
  final String childId;

  /// Репозиторий usage-сессий.
  final ParentRepository repository;

  /// Часы.
  final AppClock clock;

  /// Интервал тика в foreground.
  final Duration tickInterval;

  /// Подписываться ли на [WidgetsBinding].
  final bool observeLifecycle;

  final String Function() _sessionIdFactory;

  Timer? _timer;
  DateTime? _lastTickAt;
  DateTime? _sessionStartedAt;
  String? _sessionId;
  String _usageDate = '';
  int _remoteUsedSeconds = 0;
  int _sessionSeconds = 0;
  int? _limitMinutes;
  bool _foreground = true;
  bool _warningShown = false;
  bool _started = false;
  bool _disposed = false;

  /// Текущий снимок для UI.
  ChildScreenTimeSnapshot get snapshot => _buildSnapshot();

  /// Применяет данные dashboard.
  void applyDashboardChild(DashboardChild child) {
    if (_disposed || child.child.id != childId) {
      return;
    }
    final date = localUsageDate(clock.now());
    if (_usageDate != date) {
      _resetForNewDay(date);
    }
    _remoteUsedSeconds = child.todayUsedSeconds;
    _limitMinutes = child.dailyLimitMinutes;
    notifyListeners();
  }

  /// Запускает учёт, если ещё не запущен.
  void start() {
    if (_disposed || _started) {
      return;
    }
    _started = true;
    _usageDate = localUsageDate(clock.now());
    _beginSession();
    if (observeLifecycle) {
      WidgetsBinding.instance.addObserver(this);
    }
    _startTimer();
  }

  /// Помечает предупреждение показанным.
  void markWarningShown() {
    if (_disposed) {
      return;
    }
    _warningShown = true;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _onForeground();
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        unawaited(_onBackground());
    }
  }

  /// Тик для тестов и таймера.
  Future<void> tick() async {
    if (_disposed || !_foreground || _sessionStartedAt == null) {
      return;
    }
    final now = clock.now();
    final date = localUsageDate(now);
    if (date != _usageDate) {
      await _flush();
      _resetForNewDay(date);
      _beginSession();
    }
    final last = _lastTickAt ?? now;
    final elapsed = now.difference(last).inSeconds;
    if (elapsed > 0) {
      _sessionSeconds += elapsed;
      _lastTickAt = now;
      if (!_disposed) {
        notifyListeners();
      }
      await _flush();
    }
  }

  Future<void> _onBackground() async {
    _foreground = false;
    _timer?.cancel();
    _timer = null;
    await tick();
  }

  void _onForeground() {
    _foreground = true;
    _lastTickAt = clock.now();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(tickInterval, (_) {
      unawaited(tick());
    });
  }

  void _beginSession() {
    _sessionId = _sessionIdFactory();
    _sessionStartedAt = clock.now();
    _lastTickAt = _sessionStartedAt;
    _sessionSeconds = 0;
  }

  void _resetForNewDay(String date) {
    _usageDate = date;
    _remoteUsedSeconds = 0;
    _sessionSeconds = 0;
    _warningShown = false;
  }

  Future<void> _flush() async {
    final sessionId = _sessionId;
    final startedAt = _sessionStartedAt;
    if (sessionId == null || startedAt == null || _sessionSeconds <= 0) {
      return;
    }
    try {
      await repository.recordUsageSession(
        childId: childId,
        sessionId: sessionId,
        usageDate: _usageDate,
        durationSeconds: _sessionSeconds,
        startedAt: startedAt.toUtc(),
      );
    } on Object {
      // Офлайн-очередь внутри репозитория; UI не блокируем.
    }
  }

  ChildScreenTimeSnapshot _buildSnapshot() {
    final used = _remoteUsedSeconds + _sessionSeconds;
    final limit = _limitMinutes;
    if (limit == null) {
      return ChildScreenTimeSnapshot(
        usedSeconds: used,
        limitMinutes: null,
        isBlocked: false,
        shouldWarn: false,
        remainingSeconds: null,
      );
    }
    final remaining = limit * 60 - used;
    final blocked = remaining <= 0;
    final shouldWarn =
        !blocked && !_warningShown && remaining <= timeLimitWarning.inSeconds;
    return ChildScreenTimeSnapshot(
      usedSeconds: used,
      limitMinutes: limit,
      isBlocked: blocked,
      shouldWarn: shouldWarn,
      remainingSeconds: remaining < 0 ? 0 : remaining,
    );
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _timer?.cancel();
    if (observeLifecycle && _started) {
      WidgetsBinding.instance.removeObserver(this);
    }
    unawaited(_flush());
    super.dispose();
  }
}
