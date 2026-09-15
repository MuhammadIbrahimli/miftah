import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../theme/kids_ui.dart';
import '../data/quran_model_manager.dart';
import '../data/recitation_providers.dart';
import '../domain/recitation_exceptions.dart';

/// Перед первой проверкой чтения: спрашивает согласие и качает модель.
///
/// Возвращает `true`, если файл уже был или успешно скачан.
Future<bool> ensureQuranModelDownloaded(
  BuildContext context,
  WidgetRef ref,
) async {
  final manager = ref.read(quranModelManagerProvider);
  if (await manager.isModelDownloaded()) {
    unawaited(ref.read(onDeviceWhisperServiceProvider).warmup());
    return true;
  }
  if (!context.mounted) {
    return false;
  }
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => QuranModelDownloadSheet(manager: manager),
  );
  final downloaded = result ?? false;
  if (downloaded) {
    unawaited(ref.read(onDeviceWhisperServiceProvider).warmup());
  }
  return downloaded;
}

/// Нижний лист загрузки модуля Whisper (~180–240 МБ).
class QuranModelDownloadSheet extends StatefulWidget {
  /// Создаёт лист согласия и прогресса.
  const QuranModelDownloadSheet({required this.manager, super.key});

  /// Менеджер локального файла модели.
  final QuranModelManager manager;

  @override
  State<QuranModelDownloadSheet> createState() =>
      _QuranModelDownloadSheetState();
}

class _QuranModelDownloadSheetState extends State<QuranModelDownloadSheet> {
  late bool _downloading;
  late int _percent;
  String? _error;
  bool _watching = false;

  @override
  void initState() {
    super.initState();
    _downloading = widget.manager.isDownloading;
    _percent = widget.manager.downloadPercent;
    widget.manager.downloadProgress.addListener(_onProgress);
    if (_downloading) {
      _watchExistingDownload();
    }
  }

  @override
  void dispose() {
    widget.manager.downloadProgress.removeListener(_onProgress);
    super.dispose();
  }

  void _onProgress() {
    if (!mounted) {
      return;
    }
    setState(() => _percent = widget.manager.downloadPercent);
  }

  Future<void> _startDownload() async {
    setState(() {
      _downloading = true;
      _percent = widget.manager.downloadPercent;
      _error = null;
    });
    await _watchExistingDownload();
  }

  Future<void> _watchExistingDownload() async {
    if (_watching) {
      return;
    }
    _watching = true;
    try {
      await widget.manager.downloadModel();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on RecitationException catch (error) {
      if (error.kind == RecitationFailureKind.cancelled) {
        if (mounted) {
          Navigator.of(context).pop(false);
        }
        return;
      }
      if (mounted) {
        setState(() {
          _downloading = false;
          _watching = false;
          _error = error.userMessage;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _downloading = false;
          _watching = false;
          _error = const RecitationException(
            RecitationFailureKind.api,
          ).userMessage;
        });
      }
    }
  }

  void _cancel() {
    widget.manager.cancelDownload();
    if (!_downloading) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Icon(
              Icons.download_rounded,
              size: 40,
              color: AppColors.primary.withValues(alpha: 0.85),
            ),
            const SizedBox(height: 12),
            Text(
              _downloading ? 'Скачиваем модуль' : 'Модуль проверки чтения',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Literata',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            if (!_downloading)
              Text(
                'Для работы функции проверки чтения требуется загрузить модуль (~180–240 МБ). Скачать сейчас?',
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              )
            else ...[
              Text(
                '$_percent%',
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.small),
                child: LinearProgressIndicator(
                  value: _percent / 100,
                  minHeight: 10,
                  backgroundColor: AppColors.inputFill,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Можно пользоваться приложением — загрузка идёт в фоне',
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: kidsUiTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.l),
            if (_downloading)
              KidsButton.soft(label: 'Отменить', onPressed: _cancel)
            else ...[
              KidsButton(label: 'Скачать сейчас', onPressed: _startDownload),
              const SizedBox(height: 10),
              KidsButton.soft(
                label: 'Позже',
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
