import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../utils/child_age.dart';

/// Горизонтальный ползунок выбора возраста ребёнка (3–13 лет).
class AgeSlider extends StatelessWidget {
  /// Создаёт ползунок возраста.
  const AgeSlider({
    required this.value,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  /// Текущий возраст.
  final int value;

  /// Вызов при изменении значения.
  final ValueChanged<int> onChanged;

  /// Блокирует взаимодействие.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ageLabel(value),
          textAlign: TextAlign.center,
          style: GoogleFonts.literata(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.primaryLight,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withValues(alpha: 0.12),
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            tickMarkShape: SliderTickMarkShape.noTickMark,
            showValueIndicator: ShowValueIndicator.never,
          ),
          child: Slider(
            value: value.toDouble(),
            min: kChildAgeMin.toDouble(),
            max: kChildAgeMax.toDouble(),
            divisions: kChildAgeMax - kChildAgeMin,
            onChanged: enabled
                ? (v) => onChanged(v.round().clamp(kChildAgeMin, kChildAgeMax))
                : null,
          ),
        ),
      ],
    );
  }
}
