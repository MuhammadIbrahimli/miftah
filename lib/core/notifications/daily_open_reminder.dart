import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Час локального напоминания зайти в приложение.
const dailyOpenReminderHour = 10;

/// Минута локального напоминания зайти в приложение.
const dailyOpenReminderMinute = 0;

/// Заголовок ежедневного напоминания.
const dailyOpenReminderTitle = 'Miftah';

/// Текст ежедневного напоминания для тестировщиков.
const dailyOpenReminderBody = 'Не забудь сегодня зайти в приложение';

const _reminderId = 7201;
const _channelId = 'daily_open_reminders';
const _channelName = 'Ежедневный вход';
const _channelDescription = 'Напоминание открыть приложение, если сегодня ещё не заходили';

/// Следующий момент напоминания: если сегодня уже открывали — завтра.
DateTime nextDailyOpenReminderAt({
  required DateTime now,
  int hour = dailyOpenReminderHour,
  int minute = dailyOpenReminderMinute,
  required bool openedToday,
}) {
  var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
  if (openedToday || !scheduled.isAfter(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }
  return scheduled;
}

/// Планировщик ежедневного «зайди в приложение».
abstract interface class DailyOpenReminderScheduler {
  /// Отмечает сегодняшний заход и переносит ближайшее уведомление на завтра.
  Future<void> onAppOpened({DateTime? now});
}

/// Реализация на [FlutterLocalNotificationsPlugin].
class FlutterDailyOpenReminderScheduler implements DailyOpenReminderScheduler {
  /// Создаёт планировщик с опциональным [plugin] (для тестов).
  FlutterDailyOpenReminderScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    this.now,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Источник «сейчас»; по умолчанию системное время.
  final DateTime Function()? now;

  bool _initialized = false;
  bool _timezonesReady = false;

  /// Ближайшая запланированная дата (для тестов без плагина).
  DateTime? lastScheduledAt;

  @override
  Future<void> onAppOpened({DateTime? now}) async {
    await _ensureInitialized();
    await _requestPermission();
    final current = now ?? this.now?.call() ?? DateTime.now();
    final next = nextDailyOpenReminderAt(now: current, openedToday: true);
    lastScheduledAt = next;
    await _plugin.cancel(id: _reminderId);
    await _plugin.zonedSchedule(
      id: _reminderId,
      title: dailyOpenReminderTitle,
      body: dailyOpenReminderBody,
      scheduledDate: tz.TZDateTime.from(next, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.requestNotificationsPermission();
      return;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      await ios.requestPermissions(alert: true, badge: true);
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_timezonesReady) {
      tzdata.initializeTimeZones();
      _timezonesReady = true;
    }
    if (_initialized) {
      return;
    }
    const init = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings: init);
    _initialized = true;
  }
}

/// Планировщик-заглушка для тестов и web.
class FakeDailyOpenReminderScheduler implements DailyOpenReminderScheduler {
  /// Сколько раз вызывали [onAppOpened].
  int openedCount = 0;

  /// Ближайшая запланированная дата.
  DateTime? lastScheduledAt;

  @override
  Future<void> onAppOpened({DateTime? now}) async {
    openedCount += 1;
    lastScheduledAt = nextDailyOpenReminderAt(
      now: now ?? DateTime.now(),
      openedToday: true,
    );
  }
}

/// Провайдер планировщика ежедневного входа.
final dailyOpenReminderSchedulerProvider = Provider<DailyOpenReminderScheduler>((
  ref,
) {
  if (kIsWeb) {
    return FakeDailyOpenReminderScheduler();
  }
  return FlutterDailyOpenReminderScheduler();
});

/// Отмечает заход при старте и каждом возврате в приложение.
class DailyOpenReminderBinder extends ConsumerStatefulWidget {
  /// Оборачивает дерево приложения.
  const DailyOpenReminderBinder({required this.child, super.key});

  /// Дочерний виджет.
  final Widget child;

  @override
  ConsumerState<DailyOpenReminderBinder> createState() =>
      _DailyOpenReminderBinderState();
}

class _DailyOpenReminderBinderState
    extends ConsumerState<DailyOpenReminderBinder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_markOpened());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_markOpened());
    }
  }

  Future<void> _markOpened() async {
    if (!mounted) {
      return;
    }
    try {
      await ref.read(dailyOpenReminderSchedulerProvider).onAppOpened();
    } on Object {
      // Плагин недоступен в тестах и на части платформ — не блокируем UI.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
