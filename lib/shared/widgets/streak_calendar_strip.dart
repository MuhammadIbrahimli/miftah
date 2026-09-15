import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../features/lessons/domain/streak_calendar.dart';
import '../../theme/kids_ui.dart';

/// Календарь серии дней усердия (книга/огонь), без freeze.
///
/// Показывает число стрика и окно известных активных дней; пустые слоты —
/// дни без данных на клиенте.
class StreakCalendarStrip extends StatelessWidget {
  /// Создаёт полоску календаря стрика.
  const StreakCalendarStrip({
    required this.currentStreak,
    required this.days,
    this.compact = false,
    this.showHeader = true,
    this.todayHint,
    super.key,
  });

  /// Текущая серия с сервера ([Child.currentStreak]).
  final int currentStreak;

  /// Дни окна (обычно из [buildStreakCalendarDays]).
  final List<StreakCalendarDay> days;

  /// Компактный вид для шапки карты модулей.
  final bool compact;

  /// Показывать ли заголовок с числом дней.
  final bool showHeader;

  /// Доп. подпись вроде «не пропусти сегодня» (ритуал удержания).
  final String? todayHint;

  static Color get _fire => AppColors.streak;

  @override
  Widget build(BuildContext context) {
    final daysLabel = streakDaysLabel(currentStreak);
    final padding = compact
        ? const EdgeInsets.fromLTRB(14, 12, 14, 12)
        : const EdgeInsets.symmetric(horizontal: 20, vertical: 18);
    final circleSize = compact ? 24.0 : 28.0;
    final iconSize = compact ? 12.0 : 14.0;

    return KidsCard(
      width: double.infinity,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeader) ...[
            Row(
              children: [
                Container(
                  width: compact ? 44 : 56,
                  height: compact ? 44 : 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.starBadge,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: _fire.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.auto_stories_rounded,
                    color: AppColors.secondary,
                    size: compact ? 26 : 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$currentStreak',
                        style: TextStyle(
                          fontFamily: 'Literata',
                          fontSize: compact ? 28 : 36,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$daysLabel подряд',
                        style: kidsUiTextStyle(
                          fontSize: compact ? 13 : 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (todayHint != null && todayHint!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todayHint!,
                          style: kidsUiTextStyle(
                            fontSize: compact ? 11 : 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            Text(
              'Цепочка дней',
              style: kidsUiTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            height: compact ? 48 : 52,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = days.length;
                if (count == 0) {
                  return const SizedBox.shrink();
                }
                final slot = constraints.maxWidth / count;
                return Stack(
                  children: [
                    Positioned(
                      left: slot / 2,
                      right: slot / 2,
                      top: circleSize / 2 - 1.5,
                      child: Row(
                        children: [
                          for (var i = 0; i < count - 1; i++)
                            Expanded(
                              child: Container(
                                height: 3,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      days[i].isActive && days[i + 1].isActive
                                      ? _fire.withValues(alpha: 0.55)
                                      : AppColors.border.withValues(
                                          alpha: 0.55,
                                        ),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        for (final day in days)
                          Expanded(
                            child: Column(
                              children: [
                                Container(
                                  width: circleSize,
                                  height: circleSize,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: day.isActive
                                        ? _fire.withValues(alpha: 0.18)
                                        : AppColors.inputFill,
                                    border: Border.all(
                                      color: day.isToday
                                          ? AppColors.primary
                                          : day.isActive
                                          ? _fire
                                          : AppColors.border,
                                      width: day.isToday ? 2.5 : 1.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: day.isActive
                                      ? Icon(
                                          Icons.auto_stories_rounded,
                                          size: iconSize,
                                          color: _fire,
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  kStreakWeekdayLabels[day.date.weekday - 1],
                                  style: kidsUiTextStyle(
                                    fontSize: compact ? 9 : 10,
                                    fontWeight: FontWeight.w700,
                                    color: day.isActive || day.isToday
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Ключ для widget-тестов календаря стрика.
const kStreakCalendarStripKey = ValueKey<String>('streak_calendar_strip');
