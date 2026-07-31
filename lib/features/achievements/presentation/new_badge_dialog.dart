import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:google_fonts/google_fonts.dart';

import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_button.dart';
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
        AlertDialog(
          title: Text(
            'Новое достижение!',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondary.withValues(alpha: 0.15),
                ),
                child: Icon(
                  badgeIconData(widget.badge.iconName),
                  size: 36,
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
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [AppButton(label: 'Круто!', onPressed: widget.onDone)],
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
