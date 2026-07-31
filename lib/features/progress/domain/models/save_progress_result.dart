import '../../../achievements/domain/models/badge.dart';
import 'progress.dart';

/// Результат сохранения прогресса: запись и новые бейджи (если есть).
class SaveProgressResult {
  /// Создаёт результат сохранения прогресса.
  const SaveProgressResult({
    required this.progress,
    this.newlyAwardedBadges = const [],
  });

  /// Сохранённая запись прогресса.
  final Progress progress;

  /// Бейджи, выданные в этом запросе.
  final List<Badge> newlyAwardedBadges;
}
