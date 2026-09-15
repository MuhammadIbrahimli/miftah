import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../theme/kids_ui.dart';
import '../../theme/parent_ui.dart';
import '../../core/feedback/sound_preferences.dart';

/// Вариант оформления блока настроек звука.
enum SoundSettingsVariant {
  /// Детский UI («Мой стиль», профиль).
  child,

  /// Родительский кабинет.
  parent,
}

/// Переключатель звука и слайдер громкости (локально на устройстве).
class SoundSettingsControls extends ConsumerWidget {
  /// Создаёт блок настроек звука.
  const SoundSettingsControls({
    super.key,
    this.variant = SoundSettingsVariant.child,
  });

  /// Стиль оформления.
  final SoundSettingsVariant variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(soundEnabledProvider);
    final volume = ref.watch(soundVolumeProvider);
    final rhythmEnabled = ref.watch(rhythmEnabledProvider);

    return switch (variant) {
      SoundSettingsVariant.child => _ChildSoundControls(
        enabled: enabled,
        volume: volume,
        onEnabledChanged: (value) {
          ref.read(soundEnabledProvider.notifier).setEnabled(value);
        },
        onVolumeChanged: (value) {
          ref.read(soundVolumeProvider.notifier).setVolume(value);
        },
      ),
      SoundSettingsVariant.parent => _ParentSoundControls(
        enabled: enabled,
        volume: volume,
        rhythmEnabled: rhythmEnabled,
        onEnabledChanged: (value) {
          ref.read(soundEnabledProvider.notifier).setEnabled(value);
        },
        onVolumeChanged: (value) {
          ref.read(soundVolumeProvider.notifier).setVolume(value);
        },
        onRhythmChanged: (value) {
          ref.read(rhythmEnabledProvider.notifier).setEnabled(value);
        },
      ),
    };
  }
}

class _ChildSoundControls extends StatelessWidget {
  const _ChildSoundControls({
    required this.enabled,
    required this.volume,
    required this.onEnabledChanged,
    required this.onVolumeChanged,
  });

  final bool enabled;
  final double volume;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<double> onVolumeChanged;

  @override
  Widget build(BuildContext context) {
    return KidsCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Звук в приложении',
                  style: kidsUiTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Switch.adaptive(
                value: enabled,
                activeThumbColor: AppColors.surface,
                activeTrackColor: AppColors.primary,
                onChanged: onEnabledChanged,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Кнопки, уроки и награды',
            style: kidsUiTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          if (enabled) ...[
            const SizedBox(height: 14),
            _VolumeSlider(
              volume: volume,
              enabled: enabled,
              onChanged: onVolumeChanged,
              labelStyle: kidsUiTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ParentSoundControls extends StatelessWidget {
  const _ParentSoundControls({
    required this.enabled,
    required this.volume,
    required this.rhythmEnabled,
    required this.onEnabledChanged,
    required this.onVolumeChanged,
    required this.onRhythmChanged,
  });

  final bool enabled;
  final double volume;
  final bool rhythmEnabled;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<bool> onRhythmChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: AppSpacing.s + 3,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  size: 17,
                  color: ParentColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Звук в приложении',
                  style: parentTextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                enabled ? 'Вкл.' : 'Выкл.',
                style: parentTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ParentColors.muted,
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                value: enabled,
                activeThumbColor: ParentColors.surface,
                activeTrackColor: ParentColors.accent,
                onChanged: onEnabledChanged,
              ),
            ],
          ),
        ),
        if (enabled)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: _VolumeSlider(
              volume: volume,
              enabled: enabled,
              onChanged: onVolumeChanged,
              labelStyle: parentTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: ParentColors.muted,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.music_off_rounded,
                  size: 17,
                  color: ParentColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ритм (дафф)',
                      style: parentTextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      kRhythmAssetAvailable
                          ? 'Короткий ритм без мелодии в уроке.'
                          : 'Выключен по умолчанию. Сейчас нет звука — без мелодии.',
                      style: parentTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: ParentColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: rhythmEnabled,
                activeThumbColor: ParentColors.surface,
                activeTrackColor: ParentColors.accent,
                onChanged: onRhythmChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({
    required this.volume,
    required this.enabled,
    required this.onChanged,
    required this.labelStyle,
  });

  final double volume;
  final bool enabled;
  final ValueChanged<double> onChanged;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final percent = (volume * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('Громкость', style: labelStyle),
            const Spacer(),
            Text('$percent%', style: labelStyle),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            tickMarkShape: SliderTickMarkShape.noTickMark,
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.border,
            thumbColor: AppColors.primary,
          ),
          child: Slider(
            value: volume,
            min: 0,
            max: 1,
            divisions: 10,
            onChanged: enabled ? onChanged : null,
          ),
        ),
      ],
    );
  }
}

/// Подпись процента громкости для тестов.
String formatSoundVolumePercent(double volume) => '${(volume * 100).round()}%';
