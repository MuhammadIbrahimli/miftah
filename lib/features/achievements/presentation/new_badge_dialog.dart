import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart' hide Badge;

import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../theme/kids_ui.dart';
import '../domain/models/badge.dart';
import 'badge_icons.dart';

/// Показывает модалку «Новая печать!» с confetti и success-звуком.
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

class _NewBadgeDialogState extends State<_NewBadgeDialog>
    with SingleTickerProviderStateMixin {
  late final ConfettiController _confetti;
  late final AnimationController _pop;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.55, end: 1.08), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 40),
    ]).animate(CurvedAnimation(parent: _pop, curve: Curves.easeOut));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confetti.play();
      // celebrate() = medium haptic + assets/sounds/ui_success.wav
      uiFeedbackOf(context)?.celebrate();
      _pop.forward();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: KidsCard(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Новая печать!',
                  style: TextStyle(
                    fontFamily: 'Literata',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.m),
                ScaleTransition(
                  scale: _scale,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.starBadge,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.35),
                          blurRadius: 18,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      badgeIconData(widget.badge.iconName),
                      size: 48,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  widget.badge.title,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.badge.description,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.l),
                KidsButton(
                  label: 'Машаллах!',
                  onPressed: widget.onDone,
                  height: 52,
                  fontSize: 16,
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
            numberOfParticles: 22,
            maxBlastForce: 25,
            minBlastForce: 8,
            gravity: 0.2,
            colors: [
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
