import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../theme/kids_ui.dart';
import 'app_button.dart';
import 'child_avatar_card.dart';
import 'empty_state.dart';
import 'error_view.dart';
import 'lesson_card.dart';
import 'loading_indicator.dart';
import 'progress_stars.dart';
import 'skeletons/lesson_card_skeleton.dart';
import 'skeletons/module_card_skeleton.dart';

/// Debug-экран, показывающий все переиспользуемые виджеты в разных состояниях.
class WidgetGalleryScreen extends StatelessWidget {
  const WidgetGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Галерея виджетов')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          _section(theme, 'AppButton — Primary'),
          AppButton(label: 'Обычная', onPressed: () {}),
          const SizedBox(height: AppSpacing.s),
          const AppButton(label: 'Disabled'),
          const SizedBox(height: AppSpacing.s),
          AppButton(label: 'Загрузка', onPressed: () {}, isLoading: true),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            label: 'С иконкой',
            onPressed: () {},
            icon: Icons.play_arrow_rounded,
          ),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'KidsButton — 3D'),
          KidsButton(label: 'Играть!', onPressed: () {}),
          const SizedBox(height: AppSpacing.s),
          KidsButton(
            label: 'Дальше',
            onPressed: () {},
            color: AppColors.success,
            icon: Icons.arrow_forward_rounded,
          ),
          const SizedBox(height: AppSpacing.s),
          const KidsButton(label: 'Disabled'),
          const SizedBox(height: AppSpacing.s),
          KidsButton(label: 'Загрузка', onPressed: () {}, isLoading: true),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'KidsCard'),
          KidsCard(
            child: Text(
              'Пухлая игровая карточка',
              style: theme.textTheme.titleMedium,
            ),
          ),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'AppButton — Secondary'),
          AppButton(
            label: 'Обычная',
            onPressed: () {},
            variant: AppButtonVariant.secondary,
          ),
          const SizedBox(height: AppSpacing.s),
          const AppButton(
            label: 'Disabled',
            variant: AppButtonVariant.secondary,
          ),
          const SizedBox(height: AppSpacing.s),
          AppButton(
            label: 'Загрузка',
            onPressed: () {},
            isLoading: true,
            variant: AppButtonVariant.secondary,
          ),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'ProgressStars'),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ProgressStars(count: 0),
              ProgressStars(count: 1),
              ProgressStars(count: 2),
              ProgressStars(count: 3),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          const ProgressStars(count: 2, size: 36),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'LessonCard'),
          LessonCard(title: 'Буква Алиф', subtitle: 'Алфавит', onTap: () {}),
          LessonCard(
            title: 'Буква Ба',
            subtitle: 'Алфавит',
            stars: 2,
            progress: 0.6,
            onTap: () {},
          ),
          LessonCard(
            title: 'Буква Та',
            subtitle: 'Алфавит',
            stars: 3,
            progress: 1.0,
            onTap: () {},
          ),
          const LessonCard(
            title: 'Буква Са',
            subtitle: 'Заблокировано',
            isLocked: true,
          ),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'ChildAvatarCard'),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ChildAvatarCard(name: 'Ахмад', onTap: () {}),
                ),
                Expanded(
                  child: ChildAvatarCard(
                    name: 'Али',
                    isSelected: true,
                    onTap: () {},
                  ),
                ),
                Expanded(
                  child: ChildAvatarCard(name: 'Марьям', onTap: () {}),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'Skeleton loaders (демо)'),
          SizedBox(
            height: 200,
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
              physics: const NeverScrollableScrollPhysics(),
              children: const [ModuleCardSkeleton(), ModuleCardSkeleton()],
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          const LessonCardSkeleton(),
          const SizedBox(height: AppSpacing.s),
          const LessonCardSkeleton(),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'EmptyState (демо)'),
          _demoFrame(
            height: 260,
            child: const EmptyState(
              icon: Icons.emoji_events_rounded,
              title: 'Первая награда уже близко — пройдите урок!',
              subtitle: 'Пример пустого состояния',
            ),
          ),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'LoadingIndicator (демо)'),
          _demoFrame(height: 120, child: const LoadingIndicator()),
          const SizedBox(height: AppSpacing.s),
          _demoFrame(
            height: 140,
            child: const LoadingIndicator(message: 'Пример: загружаем…'),
          ),

          const SizedBox(height: AppSpacing.l),
          _section(theme, 'ErrorView (демо, не реальная ошибка)'),
          _demoFrame(
            height: 160,
            child: const ErrorView(message: 'Пример текста ошибки'),
          ),
          const SizedBox(height: AppSpacing.s),
          _demoFrame(
            height: 220,
            child: ErrorView(
              message: 'Пример ошибки с кнопкой',
              onRetry: () {},
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  /// Рамка для статичного демо виджета с ограниченной высотой.
  Widget _demoFrame({required double height, required Widget child}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3EDE7)),
      ),
      child: child,
    );
  }

  Widget _section(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Text(title, style: theme.textTheme.titleLarge),
    );
  }
}
