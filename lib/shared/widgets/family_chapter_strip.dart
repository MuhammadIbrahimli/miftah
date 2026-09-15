import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_theme.dart';
import '../../features/profiles/domain/family_chapter_activity.dart';
import '../../theme/kids_ui.dart';

/// Спокойная семейная плашка: кто открыл главу сегодня (без рейтинга).
class FamilyChapterStrip extends StatelessWidget {
  /// Создаёт плашку по уже посчитанной [activity].
  const FamilyChapterStrip({required this.activity, super.key});

  /// Снимок активности сиблингов.
  final FamilyChapterActivity activity;

  @override
  Widget build(BuildContext context) {
    final text = familyChapterBannerText(activity);

    return Semantics(
      label: text,
      child: Container(
        key: kFamilyChapterStripKey,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.softChip,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.family_restroom_rounded,
              size: 22,
              color: AppColors.primary.withValues(alpha: 0.85),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: kidsUiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ключ для widget-тестов семейной плашки.
const kFamilyChapterStripKey = ValueKey<String>('family_chapter_strip');
