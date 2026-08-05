import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:google_fonts/google_fonts.dart';

import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/models/badge.dart';
import 'badge_icons.dart';

/// Показывает модалку «Новое достижение!» с конфетти для каждого бейджа.
Future<void> showNewlyAwardedBadges({
  required BuildContext context,
  required List<Badge> badges,
}) async {
  for (final badge in badges) {
    if (!context.mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _NewBadgeDialog(
          badge: badge,
          onDone: () => Navigator.of(dialogContext).pop(),
        );
      },
    );
  }
}

class _NewBadgeDialog extends StatefulWidget {
  const _NewBadgeDialog({required this.badge, required this.onDone});

  final Badge badge;
  final VoidCallback onDone;

  @override
  State<_NewBadgeDialog> createState() => _NewBadgeDialogState();
}

class _NewBadgeDialogState extends State<_NewBadgeDialog> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confetti.play();
      uiFeedbackOf(context)?.celebrate();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Новое достижение!',
                  style: GoogleFonts.literata(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.m),
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.starBadge,
                  ),
                  child: Icon(
                    badgeIconData(widget.badge.iconName),
                    size: 40,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  widget.badge.title,
                  style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.badge.description,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.l),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.22),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.button),
                      child: InkWell(
                        onTap: widget.onDone,
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        child: Center(
                          child: Text(
                            'Круто!',
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirection: -pi / 2,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.05,
            numberOfParticles: 18,
            maxBlastForce: 25,
            minBlastForce: 8,
            gravity: 0.2,
            colors: const [
              AppColors.secondary,
              AppColors.success,
              AppColors.primary,
              AppColors.primaryLight,
            ],
          ),
        ),
      ],
    );
  }
}
