import 'package:flutter/material.dart';

/// Сопоставляет [iconName] из API с иконкой Material.
IconData badgeIconData(String iconName) {
  return switch (iconName) {
    'directions_walk' => Icons.directions_walk_rounded,
    'abc' => Icons.abc_rounded,
    'local_fire_department' => Icons.local_fire_department_rounded,
    'calendar_month' => Icons.calendar_month_rounded,
    'quiz' => Icons.quiz_rounded,
    'military_tech' => Icons.military_tech_rounded,
    'emoji_events' => Icons.emoji_events_rounded,
    _ => Icons.emoji_events_rounded,
  };
}

/// Форматирует дату получения бейджа для UI.
String formatBadgeEarnedAt(DateTime earnedAt) {
  final local = earnedAt.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day.$month.${local.year}';
}
