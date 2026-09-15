import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/ui_feedback.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../theme/kids_ui.dart';

/// Чекпоинт без религиозных формулировок: прослушай ещё раз и отметь.
class ListenAgainCheckpoint extends ConsumerStatefulWidget {
  /// Создаёт чекпоинт; [onPlayAgain] запускает повторное аудио.
  const ListenAgainCheckpoint({
    required this.onPlayAgain,
    required this.onCompleted,
    this.hasAudio = true,
    super.key,
  });

  /// Повторное воспроизведение (если есть аудио).
  final VoidCallback onPlayAgain;

  /// Есть ли что проигрывать.
  final bool hasAudio;

  /// После «Я слушал(а)».
  final VoidCallback onCompleted;

  @override
  ConsumerState<ListenAgainCheckpoint> createState() =>
      _ListenAgainCheckpointState();
}

class _ListenAgainCheckpointState extends ConsumerState<ListenAgainCheckpoint> {
  bool _replayed = false;
  bool _done = false;

  void _markDone() {
    if (_done) {
      return;
    }
    ref.read(uiFeedbackProvider).buttonTap();
    setState(() => _done = true);
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final canConfirm = !widget.hasAudio || _replayed;

    return Container(
      key: const ValueKey('listen_again_checkpoint'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Прослушай ещё раз',
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.hasAudio
                ? 'Нажми play, потом отметь, что слушал'
                : 'Отметь, что внимательно прочитал',
            style: kidsUiTextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          if (widget.hasAudio)
            KidsButton(
              label: _replayed ? 'Ещё раз' : 'Послушать',
              onPressed: () {
                setState(() => _replayed = true);
                widget.onPlayAgain();
              },
              height: 48,
              fontSize: 15,
            ),
          if (widget.hasAudio) const SizedBox(height: 8),
          KidsButton.outline(
            label: _done ? 'Готово' : 'Я слушал',
            onPressed: _done || !canConfirm ? null : _markDone,
            height: 48,
            fontSize: 15,
          ),
          if (widget.hasAudio && !_replayed && !_done) ...[
            const SizedBox(height: 6),
            Text(
              'Сначала нажми «Послушать»',
              style: kidsUiTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
