import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/recitation_check_result.dart';
import 'recitation_highlighted_text.dart';

/// Баннер результата проверки чтения: похвала, счётчик и мягкий прогресс.
class RecitationResultBanner extends StatelessWidget {
  /// Создаёт баннер по [result] сверки с эталоном.
  const RecitationResultBanner({required this.result, super.key});

  /// Ответ `POST /recitation/check`.
  final RecitationCheckResult result;

  @override
  Widget build(BuildContext context) {
    final ok = result.overallCorrect;
    final total = result.expectedWordCount;
    final correct = result.correctCount;
    final ratio = total <= 0 ? 0.0 : (correct / total).clamp(0.0, 1.0);
    final nearly = !ok && ratio >= 0.5;

    final fill = ok
        ? RecitationResultColors.correctFill
        : nearly
        ? RecitationResultColors.missedFill
        : RecitationResultColors.wrongFill;
    final ink = ok
        ? RecitationResultColors.correctInk
        : nearly
        ? RecitationResultColors.missedInk
        : RecitationResultColors.wrongInk;
    final border = ok
        ? RecitationResultColors.correctBorder
        : nearly
        ? RecitationResultColors.missedBorder
        : RecitationResultColors.wrongBorder;
    final icon = ok
        ? Icons.star_rounded
        : nearly
        ? Icons.auto_awesome_rounded
        : Icons.replay_rounded;

    final title = ok ? 'Молодец! Всё верно' : 'Верно $correct из $total';
    final hint = ok
        ? 'Аят прочитан красиво'
        : nearly
        ? 'Почти получилось — послушай ещё раз и повтори'
        : 'Послушай эталон и прочитай ещё раз';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: border, width: 1.6),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface.withValues(alpha: 0.72),
                  border: Border.all(color: border),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 22, color: ink),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hint,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: RecitationResultColors.onStrong.withValues(
                          alpha: 0.78,
                        ),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!ok && total > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: AppColors.surface.withValues(alpha: 0.7),
                color: ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
