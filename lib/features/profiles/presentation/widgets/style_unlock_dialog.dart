import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/mascot_speech_bubble.dart';
import '../../../../theme/kids_ui.dart';

/// Показывает детский диалог: маскот объясняет, как открыть стиль.
Future<void> showStyleUnlockDialog({
  required BuildContext context,
  required String itemLabel,
  required String requirementHint,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: KidsCard(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MascotSpeechBubble(
                pose: MascotPose.thinking,
                text: 'Ещё чуть-чуть — и «$itemLabel» станет твоим!',
                mascotSize: 88,
              ),
              const SizedBox(height: AppSpacing.m),
              Text(
                'Пока закрыто',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Literata',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Чтобы открыть «$itemLabel», нужно:\n$requirementHint',
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              KidsButton(
                label: 'Понятно!',
                onPressed: () => Navigator.of(dialogContext).pop(),
                height: 52,
                fontSize: 16,
              ),
            ],
          ),
        ),
      );
    },
  );
}
