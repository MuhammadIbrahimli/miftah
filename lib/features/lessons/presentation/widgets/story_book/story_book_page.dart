import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../shared/widgets/geometric_ornament.dart';
import '../../../../../shared/widgets/optimized_network_image.dart';
import '../../../domain/models/quiz_question.dart';
import '../../../domain/models/story_block.dart';
import '../micro_quiz_prompt.dart';
import 'story_book_audio.dart';

/// Данные одной страницы детской книги (presentation-модель).
///
/// Позволяет задавать отдельную иллюстрацию на страницу без копирования UI.
@immutable
class StoryBookPageData {
  /// Создаёт данные страницы книги.
  const StoryBookPageData({
    required this.id,
    required this.title,
    required this.blocks,
    this.illustrationRef,
    this.audioFile = '',
  });

  /// Идентификатор главы / страницы.
  final String id;

  /// Заголовок главы.
  final String title;

  /// Ref иллюстрации (первый image-блок главы) или null.
  final String? illustrationRef;

  /// Текстовые и вторичные image-блоки (без hero-иллюстрации).
  final List<StoryBlock> blocks;

  /// Файл озвучки главы.
  final String audioFile;

  /// Есть ли озвучка.
  bool get hasAudio => audioFile.isNotEmpty;
}

/// Разбирает блоки главы: первый image → иллюстрация, остальное → контент.
StoryBookPageData storyBookPageFromChapter({
  required String id,
  required String title,
  required List<StoryBlock> blocks,
  String audioFile = '',
}) {
  final sorted = [...blocks]..sort((a, b) => a.order.compareTo(b.order));
  String? illustration;
  final panel = <StoryBlock>[];
  for (final block in sorted) {
    if (block.blockType == StoryBlockType.image &&
        illustration == null &&
        block.imageRef.isNotEmpty) {
      illustration = block.imageRef;
      continue;
    }
    panel.add(block);
  }
  return StoryBookPageData(
    id: id,
    title: title,
    illustrationRef: illustration,
    blocks: panel,
    audioFile: audioFile,
  );
}

/// Переиспользуемая страница книги: иллюстрация + текст + аудио.
class StoryBookPage extends StatelessWidget {
  /// Создаёт страницу книги по [data].
  const StoryBookPage({
    required this.data,
    required this.mediaUrl,
    required this.isPlaying,
    required this.audioStarted,
    required this.audioPlayer,
    required this.onFullyRead,
    this.onToggleAudio,
    this.onDismissAudio,
    this.microQuiz,
    this.onMicroActionCompleted,
    this.bottomSlot,
    super.key,
  });

  /// Контент страницы.
  final StoryBookPageData data;

  /// Резолвер URL медиа по ref.
  final String Function(String ref) mediaUrl;

  /// Идёт ли озвучка.
  final ValueListenable<bool> isPlaying;

  /// Была ли озвучка запущена на этой странице.
  final bool audioStarted;

  /// Плеер озвучки.
  final AudioPlayer audioPlayer;

  /// Глава дочитана до конца (для engagement).
  final VoidCallback onFullyRead;

  /// Play/pause озвучки; null если аудио нет.
  final VoidCallback? onToggleAudio;

  /// Скрыть плеер озвучки и остановить воспроизведение.
  final VoidCallback? onDismissAudio;

  /// Мини-квиз на последней главе.
  final QuizQuestion? microQuiz;

  /// Мини-квиз пройден.
  final VoidCallback? onMicroActionCompleted;

  /// Слот под индикатор / кнопку завершения внутри страницы.
  final Widget? bottomSlot;

  static const Color _frame = Color(0xFFE8CFA8);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        border: Border.all(color: _frame, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        child: Stack(
          children: [
            // Тонкая декоративная внутренняя рамка.
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 42,
                    child: _Illustration(
                      imageRef: data.illustrationRef,
                      mediaUrl: mediaUrl,
                      paperColor: AppColors.background,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    flex: 58,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          data.title,
                          style: TextStyle(
                            fontFamily: 'Literata',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: _ChapterTextScrollArea(
                            onFullyRead: onFullyRead,
                            child: _PageBlocks(
                              blocks: data.blocks,
                              mediaUrl: mediaUrl,
                            ),
                          ),
                        ),
                        if (data.hasAudio && onToggleAudio != null) ...[
                          const SizedBox(height: 4),
                          ValueListenableBuilder<bool>(
                            valueListenable: isPlaying,
                            builder: (context, playing, _) {
                              return StoryBookAudioControl(
                                isPlaying: playing,
                                hasStarted: audioStarted || playing,
                                audioPlayer: audioPlayer,
                                onToggle: onToggleAudio!,
                                onDismiss: onDismissAudio,
                              );
                            },
                          ),
                        ],
                        if (microQuiz != null &&
                            onMicroActionCompleted != null) ...[
                          const SizedBox(height: 8),
                          MicroQuizPrompt(
                            question: microQuiz!,
                            title: 'Что было в этой главе',
                            onCompleted: onMicroActionCompleted!,
                          ),
                        ],
                        if (bottomSlot != null) ...[
                          const SizedBox(height: 6),
                          bottomSlot!,
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Иллюстрация в верхней части страницы (~40–45% высоты).
class _Illustration extends StatelessWidget {
  const _Illustration({
    required this.imageRef,
    required this.mediaUrl,
    required this.paperColor,
  });

  final String? imageRef;
  final String Function(String ref) mediaUrl;
  final Color paperColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: ColoredBox(
        color: AppColors.inputFill,
        child: imageRef == null || imageRef!.isEmpty
            ? Center(
                child: GeometricOrnament(
                  size: 72,
                  strokeColor: AppColors.primary.withValues(alpha: 0.35),
                  backgroundOpacity: 0.25,
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  OptimizedNetworkImage(
                    url: mediaUrl(imageRef!),
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    alignment: Alignment.center,
                    errorBuilder: (_, _) => Center(
                      child: Icon(
                        Icons.auto_stories_rounded,
                        size: 56,
                        color: AppColors.primary.withValues(alpha: 0.28),
                      ),
                    ),
                    placeholderBuilder: (context) => Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                  // Мягкое слияние низа иллюстрации с бумагой.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 36,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              paperColor.withValues(alpha: 0),
                              paperColor.withValues(alpha: 0.85),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Скролл текста: до конца или если текст целиком влезает — «прочитано».
class _ChapterTextScrollArea extends StatefulWidget {
  const _ChapterTextScrollArea({
    required this.child,
    required this.onFullyRead,
  });

  final Widget child;
  final VoidCallback onFullyRead;

  @override
  State<_ChapterTextScrollArea> createState() => _ChapterTextScrollAreaState();
}

class _ChapterTextScrollAreaState extends State<_ChapterTextScrollArea> {
  final ScrollController _controller = ScrollController();
  bool _reported = false;

  static const double _endSlack = 28;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkFullyRead());
  }

  @override
  void didUpdateWidget(covariant _ChapterTextScrollArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkFullyRead());
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() => _checkFullyRead();

  void _checkFullyRead() {
    if (_reported || !mounted || !_controller.hasClients) {
      return;
    }
    final position = _controller.position;
    if (!position.hasContentDimensions) {
      return;
    }
    if (position.maxScrollExtent <= _endSlack ||
        position.pixels >= position.maxScrollExtent - _endSlack) {
      _reported = true;
      widget.onFullyRead();
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification ||
            notification is ScrollEndNotification) {
          _checkFullyRead();
        }
        return false;
      },
      child: SingleChildScrollView(
        controller: _controller,
        physics: const BouncingScrollPhysics(),
        child: widget.child,
      ),
    );
  }
}

class _PageBlocks extends StatelessWidget {
  const _PageBlocks({required this.blocks, required this.mediaUrl});

  final List<StoryBlock> blocks;
  final String Function(String ref) mediaUrl;

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty) {
      return Text(
        'Эта страница скоро наполнится историей.',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
          height: 1.65,
        ),
      );
    }

    final children = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      if (i > 0) {
        children.add(const SizedBox(height: 12));
      }

      switch (block.blockType) {
        case StoryBlockType.text:
          children.add(
            Text(
              block.textContent ?? '',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
                height: 1.7,
              ),
            ),
          );
        case StoryBlockType.image:
          children.add(
            _InlineImage(
              imageRef: block.imageRef,
              position: block.imagePosition ?? StoryImagePosition.center,
              mediaUrl: mediaUrl,
            ),
          );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _InlineImage extends StatelessWidget {
  const _InlineImage({
    required this.imageRef,
    required this.position,
    required this.mediaUrl,
  });

  final String imageRef;
  final StoryImagePosition position;
  final String Function(String ref) mediaUrl;

  Alignment get _alignment => switch (position) {
    StoryImagePosition.left => Alignment.centerLeft,
    StoryImagePosition.right => Alignment.centerRight,
    StoryImagePosition.center => Alignment.center,
  };

  @override
  Widget build(BuildContext context) {
    if (imageRef.isEmpty) {
      return const SizedBox.shrink();
    }
    final maxWidth = MediaQuery.sizeOf(context).width * 0.42;

    return Align(
      alignment: _alignment,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: OptimizedNetworkImage(
          url: mediaUrl(imageRef),
          fit: BoxFit.contain,
          width: maxWidth,
          cacheLogicalWidth: maxWidth,
          errorBuilder: (_, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}
