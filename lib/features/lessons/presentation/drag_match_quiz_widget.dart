import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/models/quiz_question.dart';

/// Виджет квиза «перетащи и сопоставь»: элементы сверху, цели снизу.
class DragMatchQuizWidget extends StatefulWidget {
  /// Создаёт виджет сопоставления для [pairs].
  const DragMatchQuizWidget({
    required this.pairs,
    required this.onCompleted,
    super.key,
  });

  /// Пары item → target.
  final List<QuizMatchPair> pairs;

  /// Вызывается, когда все пары сопоставлены верно.
  final VoidCallback onCompleted;

  @override
  State<DragMatchQuizWidget> createState() => _DragMatchQuizWidgetState();
}

class _DragMatchQuizWidgetState extends State<DragMatchQuizWidget>
    with TickerProviderStateMixin {
  late final List<String> _items;
  late final List<String> _targets;
  late final Map<String, String> _correctByTarget;

  /// target → matched item
  final Map<String, String> _matched = {};

  /// Items currently available to drag (not yet matched).
  late Set<String> _availableItems;

  String? _shakingTarget;
  late final AnimationController _shakeController;
  late final AnimationController _scaleController;
  String? _scalingTarget;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _items = widget.pairs.map((p) => p.item).toList()..shuffle();
    _targets = widget.pairs.map((p) => p.target).toList()..shuffle();
    _correctByTarget = {
      for (final pair in widget.pairs) pair.target: pair.item,
    };
    _availableItems = _items.toSet();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _onAccept(String target, String item) async {
    if (_matched.containsKey(target) || !_availableItems.contains(item)) {
      return;
    }

    final isCorrect = _correctByTarget[target] == item;
    if (!isCorrect) {
      setState(() => _shakingTarget = target);
      await _shakeController.forward(from: 0);
      if (!mounted) {
        return;
      }
      setState(() => _shakingTarget = null);
      return;
    }

    await HapticFeedback.mediumImpact();
    setState(() {
      _matched[target] = item;
      _availableItems.remove(item);
      _scalingTarget = target;
    });
    await _scaleController.forward(from: 0);
    if (!mounted) {
      return;
    }
    setState(() => _scalingTarget = null);

    if (_matched.length == widget.pairs.length && !_completed) {
      _completed = true;
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Перетащи на правильное место',
          style: TextStyle(
            fontFamily: 'Literata',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Потяни карточку вниз к ответу',
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final item in _items)
              if (_availableItems.contains(item))
                _DraggableItemChip(
                  item: item,
                  onDragStarted: () => HapticFeedback.lightImpact(),
                )
              else
                _MatchedItemPlaceholder(label: item),
          ],
        ),
        const SizedBox(height: 28),
        for (final target in _targets) ...[
          _buildTargetSlot(target),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildTargetSlot(String target) {
    final matchedItem = _matched[target];
    final isMatched = matchedItem != null;
    final isShaking = _shakingTarget == target;
    final isScaling = _scalingTarget == target;

    Widget slot = DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        if (isMatched) {
          return false;
        }
        return _availableItems.contains(details.data);
      },
      onAcceptWithDetails: (details) => _onAccept(target, details.data),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        final borderColor = isMatched
            ? AppColors.success
            : isHovering
            ? AppColors.primary
            : AppColors.border;
        final fillColor = isMatched
            ? AppColors.success.withValues(alpha: 0.12)
            : isHovering
            ? AppColors.primaryLight
            : AppColors.surface;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: borderColor,
              width: isHovering || isMatched ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    target,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: isMatched
                        ? Text(
                            matchedItem,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                            textAlign: TextAlign.right,
                          )
                        : Text(
                            'сюда ↓',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (isShaking) {
      slot = AnimatedBuilder(
        animation: _shakeController,
        builder: (context, child) {
          final t = _shakeController.value;
          final dx = math.sin(t * math.pi * 6) * 5 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: slot,
      );
    }

    if (isScaling) {
      slot = AnimatedBuilder(
        animation: _scaleController,
        builder: (context, child) {
          final t = Curves.easeOutBack.transform(_scaleController.value);
          final scale = 1.0 + 0.08 * math.sin(t * math.pi);
          return Transform.scale(scale: scale, child: child);
        },
        child: slot,
      );
    }

    return slot;
  }
}

class _DraggableItemChip extends StatelessWidget {
  const _DraggableItemChip({required this.item, required this.onDragStarted});

  final String item;
  final VoidCallback onDragStarted;

  @override
  Widget build(BuildContext context) {
    final chip = _ItemChip(label: item, elevated: true);

    return Draggable<String>(
      data: item,
      onDragStarted: onDragStarted,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(scale: 1.06, child: chip),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: chip),
      child: chip,
    );
  }
}

class _MatchedItemPlaceholder extends StatelessWidget {
  const _MatchedItemPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.35,
      child: _ItemChip(label: label, elevated: false),
    );
  }
}

class _ItemChip extends StatelessWidget {
  const _ItemChip({required this.label, required this.elevated});

  final String label;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
