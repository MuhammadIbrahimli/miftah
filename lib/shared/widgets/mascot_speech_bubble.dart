import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_theme.dart';
import '../../theme/kids_ui.dart';

/// PNG-поза маскота (без Lottie/Rive).
enum MascotPose {
  /// Радостный — приветствие и верный ответ.
  happy,

  /// Задумчивый — неверный ответ, приглашение попробовать ещё.
  thinking,

  /// Праздничный — завершение урока ≥2★ и цель дня.
  celebrate,
}

/// Пути к PNG маскота.
abstract final class MascotAssets {
  /// Радостный маскот.
  static const happy = 'assets/images/mascot/mascot_happy.png';

  /// Задумчивый маскот.
  static const thinking = 'assets/images/mascot/mascot_thinking.png';

  /// Праздничный маскот.
  static const celebrate = 'assets/images/mascot/mascot_celebrate.png';

  /// Ассет для [pose].
  static String forPose(MascotPose pose) => switch (pose) {
    MascotPose.happy => happy,
    MascotPose.thinking => thinking,
    MascotPose.celebrate => celebrate,
  };
}

/// Короткие реплики компаньона: нейтральный русский, без хадисов
/// и без шуток над ибадатом.
abstract final class MascotLines {
  /// Неверный ответ в квизе (пока есть попытки).
  static const tryAgain = 'Попробуй ещё раз';

  /// Верный ответ в квизе или уроке.
  static const correct = 'Верно';

  /// После выполненной цели дня.
  static const showParents = 'Покажи маме и папе!';

  /// Завершение урока при ≥2★.
  static const lessonCelebrate = 'МашаЛлах!';

  /// История: страница ещё не дочитана.
  static const finishReading =
      'Сначала дочитай страницу до конца — потом листай дальше!';

  /// История: можно дочитать или дослушать озвучку.
  static const finishReadingOrListen =
      'Дочитай страницу или дослушай озвучку — и можно листать дальше!';

  /// История: на последней странице ждёт мини-вопрос.
  static const answerPageQuestion = 'Сначала ответь на вопрос внизу страницы!';
}

/// Маскот и один речевой пузырь. На экране — не больше одного.
class MascotSpeechBubble extends StatelessWidget {
  /// Создаёт компаньона с репликой [text] в позе [pose].
  const MascotSpeechBubble({
    required this.pose,
    required this.text,
    this.mascotSize = 72,
    super.key,
  });

  /// Поза PNG.
  final MascotPose pose;

  /// Текст в пузыре.
  final String text;

  /// Сторона квадрата PNG.
  final double mascotSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            MascotAssets.forPose(pose),
            key: ValueKey('mascot_${pose.name}'),
            width: mascotSize,
            height: mascotSize,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.menu_book_rounded,
              size: mascotSize * 0.64,
              color: AppColors.primary.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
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
                text,
                style: kidsUiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  height: 1.25,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
