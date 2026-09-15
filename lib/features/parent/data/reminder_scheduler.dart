import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../lessons/domain/daily_goal.dart';
import '../domain/models/parent_dashboard.dart';
import '../domain/time_limit.dart';

/// Планировщик ежедневного спокойного напоминания.
abstract interface class ReminderScheduler {
  /// Запрашивает системное разрешение. `true`, если можно показывать.
  Future<bool> requestPermission();

  /// Синхронизирует расписание с [settings] и опциональным текстом [copy].
  Future<void> sync(ParentSettings settings, {ReminderCopy? copy});

  /// Снимает все родительские напоминания.
  Future<void> cancel();
}

/// Имя ребёнка и глава для текста локального напоминания.
class ReminderCopy {
  /// Создаёт контекст текста напоминания.
  const ReminderCopy({this.childName, this.moduleTitle});

  /// Имя ребёнка (если известно).
  final String? childName;

  /// Название модуля/главы (из API или локализованной подписи).
  final String? moduleTitle;
}

/// Собирает спокойный body напоминания для родителя (без FOMO).
String buildParentReminderBody({String? childName, String? moduleTitle}) {
  final name = childName?.trim();
  final module = moduleTitle?.trim();
  final hasName = name != null && name.isNotEmpty;
  final hasModule = module != null && module.isNotEmpty;

  if (hasName && hasModule) {
    return 'У $name сегодня короткая глава — $module';
  }
  if (hasName) {
    return 'У $name сегодня короткое занятие в книге знаний';
  }
  if (hasModule) {
    return 'Сегодня короткая глава — $module';
  }
  return 'Пора открыть книгу знаний — короткое занятие на сегодня';
}

/// Выбирает имя и главу для напоминания из детей дашборда.
Future<ReminderCopy> resolveReminderCopy({
  required List<DashboardChild> children,
  required Future<String?> Function(String childId) readPreferredModule,
  String? Function(String moduleId)? moduleTitleFallback,
}) async {
  if (children.isEmpty) {
    return const ReminderCopy();
  }

  for (final item in children) {
    final moduleId = await readPreferredModule(item.child.id);
    final title = _moduleTitleFor(
      item,
      moduleId,
      fallback: moduleTitleFallback,
    );
    if (title != null) {
      return ReminderCopy(childName: item.child.name, moduleTitle: title);
    }
  }

  final first = children.first;
  final moduleId = await readPreferredModule(first.child.id);
  return ReminderCopy(
    childName: first.child.name,
    moduleTitle: _moduleTitleFor(
      first,
      moduleId,
      fallback: moduleTitleFallback,
    ),
  );
}

String? _moduleTitleFor(
  DashboardChild child,
  String? moduleId, {
  String? Function(String moduleId)? fallback,
}) {
  if (moduleId == null || moduleId.isEmpty) {
    return null;
  }
  for (final progress in child.moduleProgress) {
    if (moduleIdsMatch(progress.moduleId, moduleId)) {
      final title = progress.title.trim();
      if (title.isNotEmpty) {
        return title;
      }
    }
  }
  final fromFallback = fallback?.call(moduleId)?.trim();
  if (fromFallback != null && fromFallback.isNotEmpty) {
    return fromFallback;
  }
  return null;
}

const _reminderId = 7101;
const _channelId = 'parent_reminders';
const _channelName = 'Напоминания';
const _channelDescription = 'Спокойные ежедневные напоминания для родителей';

/// Реализация на [FlutterLocalNotificationsPlugin].
class FlutterReminderScheduler implements ReminderScheduler {
  /// Создаёт планировщик с опциональным [plugin] (для тестов).
  FlutterReminderScheduler({FlutterLocalNotificationsPlugin? plugin, this.now})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// Источник «сейчас»; по умолчанию системное время.
  final DateTime Function()? now;

  bool _initialized = false;
  bool _timezonesReady = false;

  /// Последний body (для тестов без плагина).
  String? lastBody;

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? true;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final granted = await ios.requestPermissions(alert: true, badge: true);
      return granted ?? false;
    }
    return true;
  }

  @override
  Future<void> sync(ParentSettings settings, {ReminderCopy? copy}) async {
    await _ensureInitialized();
    final parsed = parseReminderTime(settings.reminderTime);
    if (!settings.remindersEnabled || parsed == null) {
      await cancel();
      return;
    }
    final (hour, minute) = parsed;
    final body = buildParentReminderBody(
      childName: copy?.childName,
      moduleTitle: copy?.moduleTitle,
    );
    lastBody = body;
    await _plugin.zonedSchedule(
      id: _reminderId,
      title: 'Miftah',
      body: body,
      scheduledDate: _nextInstance(hour, minute),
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

  @override
  Future<void> cancel() async {
    await _ensureInitialized();
    await _plugin.cancel(id: _reminderId);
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

  tz.TZDateTime _nextInstance(int hour, int minute) {
    final current = now?.call() ?? DateTime.now();
    var scheduled = DateTime(
      current.year,
      current.month,
      current.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(current)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(scheduled, tz.UTC);
  }
}

/// Планировщик-заглушка для тестов и платформ без уведомлений.
class FakeReminderScheduler implements ReminderScheduler {
  /// Было ли запрошено разрешение.
  bool permissionRequested = false;

  /// Разрешать ли уведомления.
  bool permissionGranted = true;

  /// Последние синхронизированные настройки.
  ParentSettings? lastSettings;

  /// Последний текст напоминания.
  ReminderCopy? lastCopy;

  /// Последний собранный body.
  String? lastBody;

  /// Сколько раз вызывали [cancel].
  int cancelCount = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequested = true;
    return permissionGranted;
  }

  @override
  Future<void> sync(ParentSettings settings, {ReminderCopy? copy}) async {
    lastSettings = settings;
    lastCopy = copy;
    lastBody = buildParentReminderBody(
      childName: copy?.childName,
      moduleTitle: copy?.moduleTitle,
    );
    if (!settings.remindersEnabled || settings.reminderTime == null) {
      cancelCount += 1;
    }
  }

  @override
  Future<void> cancel() async {
    cancelCount += 1;
    lastSettings = null;
    lastCopy = null;
    lastBody = null;
  }
}

/// Провайдер планировщика напоминаний.
final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  if (kIsWeb) {
    return FakeReminderScheduler();
  }
  return FlutterReminderScheduler();
});
