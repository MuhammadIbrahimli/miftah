/// Источник текущего времени — подменяется в тестах.
abstract interface class AppClock {
  /// Текущий момент.
  DateTime now();
}

/// Системные часы устройства.
class SystemClock implements AppClock {
  /// Создаёт системные часы.
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Управляемые часы для тестов.
class FakeClock implements AppClock {
  /// Создаёт часы с начальным [nowValue].
  FakeClock(this.nowValue);

  /// Текущее значение часов.
  DateTime nowValue;

  @override
  DateTime now() => nowValue;

  /// Сдвигает часы на [duration].
  void advance(Duration duration) {
    nowValue = nowValue.add(duration);
  }
}
