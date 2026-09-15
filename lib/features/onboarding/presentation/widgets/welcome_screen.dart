import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/lesson_chrome.dart';

/// Экран приветствия: full-bleed иллюстрация + одна 3D-кнопка.
class WelcomeScreen extends StatelessWidget {
  /// Создаёт экран приветствия.
  const WelcomeScreen({required this.onStart, super.key});

  /// Обработчик кнопки «Начать».
  final VoidCallback onStart;

  /// Соотношение сторон `onboarding_welcome.png` (1536×1024).
  static const _imageAspect = 1536 / 1024;

  /// Горизонтальный фокус лица мальчика в исходнике (0..1).
  static const _boyFocusX = 0.22;

  /// Доля ширины экрана, где должно быть лицо (чуть слева, не под текстом).
  static const _boyScreenX = 0.18;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenW = constraints.maxWidth;
          final screenH = constraints.maxHeight;
          // Как BoxFit.cover по высоте: кадр на всю высоту, обрезка по бокам.
          final imageW = screenH * _imageAspect;
          final maxOffset = (imageW - screenW).clamp(0.0, double.infinity);
          // Лицо слева (~18%), центр экрана остаётся светлым пейзажем под текстом.
          final offset = (_boyFocusX * imageW - _boyScreenX * screenW).clamp(
            0.0,
            maxOffset,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              ClipRect(
                child: Stack(
                  children: [
                    Positioned(
                      left: -offset,
                      top: 0,
                      width: imageW,
                      height: screenH,
                      child: Image.asset(
                        'assets/images/onboarding_welcome.png',
                        fit: BoxFit.fill,
                        cacheWidth:
                            (MediaQuery.sizeOf(context).width *
                                    MediaQuery.devicePixelRatioOf(context))
                                .ceil(),
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: AppColors.primaryLight,
                          child: Center(
                            child: Icon(
                              Icons.auto_stories_rounded,
                              size: 96,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0x33000000),
                      const Color(0x00000000),
                      AppColors.background.withValues(alpha: 0.72),
                      AppColors.background,
                    ],
                    stops: const [0, 0.28, 0.56, 1],
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    // На низких экранах (SE) текст ниже — меньше пересечения с головой.
                    Spacer(flex: screenH < 700 ? 4 : 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(
                            'Обучение Исламу, которое действительно '
                            'нравится детям',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Literata',
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Короткие уроки, добрые истории и спокойный '
                            'темп — чтобы ребёнок открывал знания с радостью.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.82,
                              ),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 1),
                    LessonBottomAction(label: 'Начать', onPressed: onStart),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
