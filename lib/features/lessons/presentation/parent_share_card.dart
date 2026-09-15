import 'package:flutter/material.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/geometric_ornament.dart';
import '../../../shared/widgets/mascot_speech_bubble.dart';
import '../../../theme/kids_ui.dart';
import '../domain/streak_calendar.dart';
import 'modules_greeting.dart';

/// Ключ для widget-тестов вечерней карточки.
const kParentShareCardKey = ValueKey<String>('parent_share_card');

/// Показывает крупную карточку «покажи маме и папе» (без шаринга).
Future<void> showParentShareCard({
  required BuildContext context,
  required String? childName,
  required String achievedTitle,
  required int currentStreak,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return _ParentShareCardDialog(
        childName: childName,
        achievedTitle: achievedTitle,
        currentStreak: currentStreak,
        onDone: () => Navigator.of(dialogContext).pop(),
      );
    },
  );
}

class _ParentShareCardDialog extends StatelessWidget {
  const _ParentShareCardDialog({
    required this.childName,
    required this.achievedTitle,
    required this.currentStreak,
    required this.onDone,
  });

  final String? childName;
  final String achievedTitle;
  final int currentStreak;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final name = childName?.trim();
    final hasName = name != null && name.isNotEmpty;
    final streakLabel = streakDaysLabel(currentStreak);

    return Dialog(
      key: kParentShareCardKey,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.kidsCardBorderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surface,
              Color.lerp(AppColors.surface, AppColors.primaryLight, 0.55)!,
              Color.lerp(AppColors.surface, AppColors.starBadge, 0.45)!,
            ],
            stops: const [0.0, 0.55, 1.0],
          ),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.14),
              blurRadius: 28,
              offset: const Offset(0, 14),
            ),
            ...kidsCardShadows(),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppRadius.kidsCardBorderRadius,
          child: Stack(
            children: [
              Positioned(
                top: -18,
                right: -14,
                child: Opacity(
                  opacity: 0.55,
                  child: GeometricOrnament(
                    size: 88,
                    strokeColor: AppColors.secondary,
                    backgroundOpacity: 0.35,
                  ),
                ),
              ),
              Positioned(
                bottom: 72,
                left: -22,
                child: Opacity(
                  opacity: 0.4,
                  child: GeometricOrnament(
                    size: 72,
                    strokeColor: AppColors.primary,
                    backgroundOpacity: 0.3,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface.withValues(alpha: 0.9),
                        border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.45),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.secondary.withValues(alpha: 0.22),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        MascotAssets.celebrate,
                        width: 88,
                        height: 88,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.menu_book_rounded,
                          size: 56,
                          color: AppColors.primary.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.border, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        MascotLines.showParents,
                        textAlign: TextAlign.center,
                        style: kidsUiTextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      hasName ? name : 'Сегодняшняя глава',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Literata',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softChip,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        modulesParentShareAchievement(achievedTitle),
                        textAlign: TextAlign.center,
                        style: kidsUiTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ),
                    if (currentStreak > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.starBadge.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_stories_rounded,
                              size: 16,
                              color: AppColors.streak,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              modulesParentShareStreak('$streakLabel подряд'),
                              style: kidsUiTextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.m),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        border: Border.all(
                          color: AppColors.success.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.family_restroom_rounded,
                            size: 20,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              modulesParentShareTellAdults(),
                              style: kidsUiTextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    KidsButton(
                      label: 'Готово',
                      onPressed: onDone,
                      height: 52,
                      fontSize: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
