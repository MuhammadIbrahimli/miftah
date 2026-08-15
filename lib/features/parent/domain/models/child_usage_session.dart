/// Идемпотентная сессия использования приложения ребёнком.
class ChildUsageSession {
  const ChildUsageSession({
    required this.sessionId,
    required this.childId,
    required this.usageDate,
    required this.durationSeconds,
    required this.startedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String sessionId;
  final String childId;
  final String usageDate;
  final int durationSeconds;
  final DateTime startedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ChildUsageSession.fromJson(Map<String, dynamic> json) {
    return ChildUsageSession(
      sessionId: _requiredString(
        json['session_id'] ?? json['id'],
        'usage_session.session_id',
      ),
      childId: _requiredString(json['child_id'], 'usage_session.child_id'),
      usageDate: _requiredString(
        json['usage_date'],
        'usage_session.usage_date',
      ),
      durationSeconds: _requiredInt(
        json['duration_seconds'],
        'usage_session.duration_seconds',
      ),
      startedAt: _requiredDateTime(
        json['started_at'],
        'usage_session.started_at',
      ),
      createdAt: _nullableDateTime(
        json['created_at'],
        'usage_session.created_at',
      ),
      updatedAt: _nullableDateTime(
        json['updated_at'],
        'usage_session.updated_at',
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'session_id': sessionId,
    'child_id': childId,
    'usage_date': usageDate,
    'duration_seconds': durationSeconds,
    'started_at': startedAt.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}

String _requiredString(Object? value, String field) {
  if (value is String) return value;
  if (value is num || value is bool) return value.toString();
  throw StateError('Отсутствует или некорректно поле $field');
}

int _requiredInt(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw StateError('Отсутствует или некорректно поле $field');
}

DateTime _requiredDateTime(Object? value, String field) {
  final parsed = _nullableDateTime(value, field);
  if (parsed != null) return parsed;
  throw StateError('Отсутствует обязательное поле $field');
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
