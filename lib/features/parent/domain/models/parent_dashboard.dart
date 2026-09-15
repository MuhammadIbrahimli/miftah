import '../../../profiles/domain/models/child.dart';

const Object _unset = Object();

/// Сводка об аккаунте родителя.
class ParentSummary {
  const ParentSummary({
    required this.id,
    required this.subscriptionStatus,
    required this.name,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String? subscriptionStatus;
  final String name;
  final String email;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ParentSummary.fromJson(Map<String, dynamic> json) {
    return ParentSummary(
      id: _requiredInt(json['id'], 'parent.id'),
      subscriptionStatus: _nullableString(json['subscription_status']),
      name: _requiredString(json['name'], 'parent.name'),
      email: _requiredString(json['email'], 'parent.email'),
      createdAt: _nullableDateTime(json['created_at'], 'parent.created_at'),
      updatedAt: _nullableDateTime(json['updated_at'], 'parent.updated_at'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'subscription_status': subscriptionStatus,
    'name': name,
    'email': email,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}

/// Настройки родительского аккаунта.
class ParentSettings {
  const ParentSettings({
    required this.remindersEnabled,
    required this.reminderTime,
    required this.timezone,
  });

  final bool remindersEnabled;
  final String? reminderTime;
  final String timezone;

  factory ParentSettings.fromJson(Map<String, dynamic> json) {
    return ParentSettings(
      remindersEnabled: _requiredBool(
        json['reminders_enabled'],
        'settings.reminders_enabled',
      ),
      reminderTime: _nullableString(json['reminder_time']),
      timezone: _requiredString(json['timezone'], 'settings.timezone'),
    );
  }

  ParentSettings copyWith({
    bool? remindersEnabled,
    Object? reminderTime = _unset,
    String? timezone,
  }) {
    return ParentSettings(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderTime: identical(reminderTime, _unset)
          ? this.reminderTime
          : reminderTime as String?,
      timezone: timezone ?? this.timezone,
    );
  }

  Map<String, dynamic> toJson() => {
    'reminders_enabled': remindersEnabled,
    'reminder_time': reminderTime,
    'timezone': timezone,
  };
}

/// Прогресс ребёнка внутри одного учебного модуля.
class ModuleProgress {
  const ModuleProgress({
    required this.moduleId,
    required this.title,
    required this.completedLessons,
    required this.totalLessons,
    required this.progressPercent,
  });

  final String moduleId;
  final String title;
  final int completedLessons;
  final int totalLessons;
  final int progressPercent;

  factory ModuleProgress.fromJson(Map<String, dynamic> json) {
    return ModuleProgress(
      moduleId: _requiredString(json['module_id'], 'module_progress.module_id'),
      title: _requiredString(json['title'], 'module_progress.title'),
      completedLessons: _requiredInt(
        json['completed_lessons'],
        'module_progress.completed_lessons',
      ),
      totalLessons: _requiredInt(
        json['total_lessons'],
        'module_progress.total_lessons',
      ),
      progressPercent: _requiredInt(
        json['progress_percent'],
        'module_progress.progress_percent',
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'module_id': moduleId,
    'title': title,
    'completed_lessons': completedLessons,
    'total_lessons': totalLessons,
    'progress_percent': progressPercent,
  };
}

/// Урок, завершённый сегодня (из `GET /parent/dashboard`).
class TodayCompletedLesson {
  const TodayCompletedLesson({
    required this.title,
    required this.moduleId,
  });

  final String title;
  final String moduleId;

  factory TodayCompletedLesson.fromJson(Map<String, dynamic> json) {
    return TodayCompletedLesson(
      title: _requiredString(json['title'], 'today_completed_lessons.title'),
      moduleId: _requiredString(
        json['module_id'],
        'today_completed_lessons.module_id',
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'module_id': moduleId,
  };
}

/// Ребёнок с данными родительской панели.
class DashboardChild {
  const DashboardChild({
    required this.child,
    required this.dailyLimitMinutes,
    required this.moduleProgress,
    required this.todayUsedSeconds,
    this.todayCompletedLessons = const [],
  });

  final Child child;
  final int? dailyLimitMinutes;
  final List<ModuleProgress> moduleProgress;
  final int todayUsedSeconds;
  final List<TodayCompletedLesson> todayCompletedLessons;

  factory DashboardChild.fromJson(Map<String, dynamic> json) {
    return DashboardChild(
      child: Child.fromJson(_normalizeChildJson(json)),
      dailyLimitMinutes: _nullableInt(
        json['daily_limit_minutes'],
        'child.daily_limit_minutes',
      ),
      moduleProgress: _mapList(
        json['module_progress'],
        'child.module_progress',
      ).map(ModuleProgress.fromJson).toList(growable: false),
      todayUsedSeconds: _requiredInt(
        json['today_used_seconds'],
        'child.today_used_seconds',
      ),
      todayCompletedLessons: json['today_completed_lessons'] == null
          ? const []
          : _mapList(
              json['today_completed_lessons'],
              'child.today_completed_lessons',
            ).map(TodayCompletedLesson.fromJson).toList(growable: false),
    );
  }

  DashboardChild copyWith({
    Child? child,
    Object? dailyLimitMinutes = _unset,
    List<ModuleProgress>? moduleProgress,
    int? todayUsedSeconds,
    List<TodayCompletedLesson>? todayCompletedLessons,
  }) {
    return DashboardChild(
      child: child ?? this.child,
      dailyLimitMinutes: identical(dailyLimitMinutes, _unset)
          ? this.dailyLimitMinutes
          : dailyLimitMinutes as int?,
      moduleProgress: moduleProgress ?? this.moduleProgress,
      todayUsedSeconds: todayUsedSeconds ?? this.todayUsedSeconds,
      todayCompletedLessons:
          todayCompletedLessons ?? this.todayCompletedLessons,
    );
  }

  Map<String, dynamic> toJson() => {
    ...child.toJson(),
    'daily_limit_minutes': dailyLimitMinutes,
    'module_progress': moduleProgress.map((item) => item.toJson()).toList(),
    'today_used_seconds': todayUsedSeconds,
    'today_completed_lessons': todayCompletedLessons
        .map((item) => item.toJson())
        .toList(),
  };
}

/// Полезная нагрузка `GET /parent/dashboard`.
class ParentDashboard {
  const ParentDashboard({
    required this.parent,
    required this.settings,
    required this.children,
  });

  final ParentSummary parent;
  final ParentSettings settings;
  final List<DashboardChild> children;

  factory ParentDashboard.fromJson(Map<String, dynamic> json) {
    return ParentDashboard(
      parent: ParentSummary.fromJson(_requiredMap(json['parent'], 'parent')),
      settings: ParentSettings.fromJson(
        _requiredMap(json['settings'], 'settings'),
      ),
      children: _mapList(
        json['children'],
        'children',
      ).map(DashboardChild.fromJson).toList(growable: false),
    );
  }

  ParentDashboard copyWith({
    ParentSummary? parent,
    ParentSettings? settings,
    List<DashboardChild>? children,
  }) {
    return ParentDashboard(
      parent: parent ?? this.parent,
      settings: settings ?? this.settings,
      children: children ?? this.children,
    );
  }

  Map<String, dynamic> toJson() => {
    'parent': parent.toJson(),
    'settings': settings.toJson(),
    'children': children.map((child) => child.toJson()).toList(),
  };
}

Map<String, dynamic> _normalizeChildJson(Map<String, dynamic> json) {
  return {
    'id': _requiredString(json['id'], 'child.id'),
    'parent_id': _requiredInt(json['parent_id'], 'child.parent_id'),
    'name': _requiredString(json['name'], 'child.name'),
    'age': _requiredInt(json['age'], 'child.age'),
    'avatar_id': _requiredString(json['avatar_id'], 'child.avatar_id'),
    'palette_id': _nullableString(json['palette_id']),
    'theme_id': _nullableString(json['theme_id']),
    'avatar_frame_id': _nullableString(json['avatar_frame_id']),
    'has_pin': _boolOrDefault(json['has_pin'], false, 'child.has_pin'),
    'current_streak': _intOrDefault(
      json['current_streak'],
      0,
      'child.current_streak',
    ),
    'longest_streak': _intOrDefault(
      json['longest_streak'],
      0,
      'child.longest_streak',
    ),
    'last_activity_date': _nullableDateTime(
      json['last_activity_date'],
      'child.last_activity_date',
    )?.toIso8601String(),
    'total_points': _intOrDefault(
      json['total_points'],
      0,
      'child.total_points',
    ),
    'created_at': _requiredDateTime(
      json['created_at'],
      'child.created_at',
    ).toIso8601String(),
    'updated_at': _requiredDateTime(
      json['updated_at'],
      'child.updated_at',
    ).toIso8601String(),
  };
}

Map<String, dynamic> _requiredMap(Object? value, String field) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw StateError('Ожидался JSON-объект в поле $field');
}

List<Map<String, dynamic>> _mapList(Object? value, String field) {
  if (value is! List) {
    throw StateError('Ожидался JSON-массив в поле $field');
  }
  return [for (final item in value) _requiredMap(item, '$field[]')];
}

String _requiredString(Object? value, String field) {
  final parsed = _nullableString(value);
  if (parsed == null) throw StateError('Отсутствует обязательное поле $field');
  return parsed;
}

String? _nullableString(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  throw StateError('Не удалось преобразовать значение в строку');
}

int _requiredInt(Object? value, String field) {
  final parsed = _nullableInt(value, field);
  if (parsed == null) throw StateError('Отсутствует обязательное поле $field');
  return parsed;
}

int? _nullableInt(Object? value, String field) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw StateError('Не удалось преобразовать поле $field в int');
}

int _intOrDefault(Object? value, int fallback, String field) {
  return value == null ? fallback : _requiredInt(value, field);
}

bool _requiredBool(Object? value, String field) {
  if (value is bool) return value;
  if (value is num && (value == 0 || value == 1)) return value == 1;
  if (value is String) {
    if (value == '1' || value.toLowerCase() == 'true') return true;
    if (value == '0' || value.toLowerCase() == 'false') return false;
  }
  throw StateError('Не удалось преобразовать поле $field в bool');
}

bool _boolOrDefault(Object? value, bool fallback, String field) {
  return value == null ? fallback : _requiredBool(value, field);
}

DateTime _requiredDateTime(Object? value, String field) {
  final parsed = _nullableDateTime(value, field);
  if (parsed == null) throw StateError('Отсутствует обязательное поле $field');
  return parsed;
}

DateTime? _nullableDateTime(Object? value, String field) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw StateError('Не удалось преобразовать поле $field в дату');
}
