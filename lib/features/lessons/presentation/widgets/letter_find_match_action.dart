import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/ui_feedback.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_text_scale.dart';
import '../../../../shared/widgets/mascot_speech_bubble.dart';
import '../../../../theme/kids_ui.dart';
import '../../domain/letter_find_match.dart';
import '../../domain/models/letter.dart';

/// Микро-действие алфавита: «Найди такую же» среди 3 глифов.
class LetterFindMatchAction extends ConsumerStatefulWidget {
  /// Создаёт действие для [target] среди [allLetters].
  const LetterFindMatchAction({
    required this.target,
    required this.allLetters,
    required this.onCompleted,
    this.initialOptions,
    super.key,
  });

  /// Целевая буква страницы.
  final Letter target;

  /// Все буквы урока (для отвлекающих).
  final List<Letter> allLetters;

  /// Вызывается один раз после верного ответа.
  final VoidCallback onCompleted;

  /// Готовые варианты (для тестов); иначе собираются из [allLetters].
  final List<LetterFindOption>? initialOptions;

  @override
  ConsumerState<LetterFindMatchAction> createState() =>
      _LetterFindMatchActionState();
}

class _LetterFindMatchActionState extends ConsumerState<LetterFindMatchAction> {
  late List<LetterFindOption> _options;
  bool _done = false;
  bool _wrongFlash = false;
  MascotPose? _mascotPose;
  String? _mascotLine;

  @override
  void initState() {
    super.initState();
    _options =
        widget.initialOptions ??
        buildLetterFindOptions(
          target: widget.target,
          allLetters: widget.allLetters,
        );
  }

  @override
  void didUpdateWidget(covariant LetterFindMatchAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target.id != widget.target.id) {
      _options =
          widget.initialOptions ??
          buildLetterFindOptions(
            target: widget.target,
            allLetters: widget.allLetters,
          );
      _done = false;
      _wrongFlash = false;
      _mascotPose = null;
      _mascotLine = null;
    }
  }

  void _onTap(LetterFindOption option) {
    if (_done) {
      return;
    }
    if (option.isTarget) {
      ref.read(uiFeedbackProvider).quizAnswerSelected(isCorrect: true);
      setState(() {
        _done = true;
        _wrongFlash = false;
        _mascotPose = MascotPose.happy;
        _mascotLine = MascotLines.correct;
      });
      widget.onCompleted();
      return;
    }
    ref.read(uiFeedbackProvider).quizAnswerWrong();
    setState(() {
      _wrongFlash = true;
      _mascotPose = MascotPose.thinking;
      _mascotLine = MascotLines.tryAgain;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_options.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Найди такую же',
          key: const ValueKey('letter_find_match_title'),
          style: TextStyle(
            fontFamily: 'Literata',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Нажми на букву как сверху',
          style: kidsUiTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < _options.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _GlyphChoice(
                  option: _options[i],
                  enabled: !_done,
                  highlightWrong: _wrongFlash && !_options[i].isTarget,
                  onTap: () => _onTap(_options[i]),
                  semanticsKey: ValueKey(
                    'letter_find_glyph_${widget.target.id}_${_options[i].glyph}',
                  ),
                ),
              ),
            ],
          ],
        ),
        if (_mascotPose != null && _mascotLine != null) ...[
          const SizedBox(height: 12),
          MascotSpeechBubble(pose: _mascotPose!, text: _mascotLine!),
        ],
      ],
    );
  }
}

class _GlyphChoice extends StatelessWidget {
  const _GlyphChoice({
    required this.option,
    required this.enabled,
    required this.highlightWrong,
    required this.onTap,
    required this.semanticsKey,
  });

  final LetterFindOption option;
  final bool enabled;
  final bool highlightWrong;
  final VoidCallback onTap;
  final Key semanticsKey;

  @override
  Widget build(BuildContext context) {
    final borderColor = highlightWrong
        ? AppColors.error.withValues(alpha: 0.55)
        : AppColors.border;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.cardLarge),
      child: InkWell(
        key: semanticsKey,
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        child: Container(
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              option.glyph,
              style: arabicLargeTextStyle(
                fontSize: 48,
                color: AppColors.primary,
              ),
              textScaler: LessonTextScale.arabicLargeOf(context),
              textDirection: TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
  }
}
