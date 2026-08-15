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
    'menu_book' => Icons.menu_book_rounded,
    'library_books' => Icons.library_books_rounded,
    'date_range' => Icons.date_range_rounded,
    'workspace_premium' => Icons.workspace_premium_rounded,
    'fact_check' => Icons.fact_check_rounded,
    'stars' => Icons.stars_rounded,
    'auto_stories' => Icons.auto_stories_rounded,
    'history_edu' => Icons.history_edu_rounded,
    'volunteer_activism' => Icons.volunteer_activism_rounded,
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
