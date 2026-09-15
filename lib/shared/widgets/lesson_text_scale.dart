import 'package:flutter/material.dart';

/// Ограничивает системный масштаб текста на детских экранах урока и квиза.
///
/// Диапазон 1.0–1.3: ребёнок с крупным шрифтом системы может увеличить
/// текст, но сетка форм буквы и варианты квиза не разваливаются.
/// Не отключает accessibility глобально в [MaterialApp].
class LessonTextScale extends StatelessWidget {
  /// Оборачивает [child] clamped [TextScaler].
  const LessonTextScale({required this.child, super.key});

  /// Нижняя граница: не уменьшаем относительно 100%.
  static const double minScale = 1.0;

  /// Верхняя граница для сеток урока и квиза.
  static const double maxScale = 1.3;

  /// Более жёсткий потолок для глифа ~112px, чтобы буква не вытекала.
  static const double arabicLargeMaxScale = 1.15;

  /// Содержимое экрана урока или квиза.
  final Widget child;

  /// Масштаб 1.0–1.3 относительно текущего [MediaQuery].
  static TextScaler of(BuildContext context) {
    return MediaQuery.textScalerOf(
      context,
    ).clamp(minScaleFactor: minScale, maxScaleFactor: maxScale);
  }

  /// Масштаб для крупных арабских глифов ([arabicLargeMaxScale]).
  static TextScaler arabicLargeOf(BuildContext context) {
    return MediaQuery.textScalerOf(
      context,
    ).clamp(minScaleFactor: minScale, maxScaleFactor: arabicLargeMaxScale);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: of(context)),
      child: child,
    );
  }
}
