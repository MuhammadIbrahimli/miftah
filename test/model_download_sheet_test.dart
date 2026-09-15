import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/feedback/ui_feedback.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/features/recitation/data/quran_model_manager.dart';
import 'package:miftah/features/recitation/presentation/model_download_sheet.dart';

void main() {
  Widget app(Widget home) {
    return ProviderScope(
      overrides: [
        uiFeedbackProvider.overrideWithValue(UiFeedback(soundEnabled: false)),
      ],
      child: MaterialApp(home: home),
    );
  }

  testWidgets(
    'QuranModelDownloadSheet спрашивает согласие и показывает прогресс',
    (tester) async {
      final manager = _ProgressManager();

      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              return Scaffold(
                body: TextButton(
                  onPressed: () {
                    showModalBottomSheet<bool>(
                      context: context,
                      builder: (_) => QuranModelDownloadSheet(manager: manager),
                    );
                  },
                  child: const Text('open'),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Для работы функции проверки чтения требуется загрузить модуль (~180–240 МБ). Скачать сейчас?',
        ),
        findsOneWidget,
      );
      expect(find.text('Скачать сейчас'), findsOneWidget);

      await tester.tap(find.text('Скачать сейчас'));
      await tester.pump();

      expect(find.text('Скачиваем модуль'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Отменить'), findsOneWidget);
      expect(manager.started, isTrue);

      manager.finish.complete();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'повторное открытие листа показывает прогресс, а не Скачать',
    (tester) async {
      final manager = _ProgressManager();

      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              return Scaffold(
                body: TextButton(
                  onPressed: () {
                    showModalBottomSheet<bool>(
                      context: context,
                      builder: (_) =>
                          QuranModelDownloadSheet(manager: manager),
                    );
                  },
                  child: const Text('open'),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Скачать сейчас'));
      await tester.pump();
      expect(find.text('40%'), findsOneWidget);

      Navigator.of(tester.element(find.text('40%'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Скачать сейчас'), findsNothing);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Скачиваем модуль'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.text('Скачать сейчас'), findsNothing);
      expect(find.text('Отменить'), findsOneWidget);

      manager.finish.complete();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('QuranModelDownloadSheet закрывается по Позже', (tester) async {
    var popped = false;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () async {
                  final result = await showModalBottomSheet<bool>(
                    context: context,
                    builder: (_) =>
                        QuranModelDownloadSheet(manager: _ProgressManager()),
                  );
                  popped = result == false;
                },
                child: const Text('open'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Позже'));
    await tester.pumpAndSettle();
    expect(popped, isTrue);
  });
}

class _ProgressManager extends QuranModelManager {
  _ProgressManager()
    : super(
        apiClient: ApiClient(secureStorage: const FlutterSecureStorage()),
        documentsDirectory: () async =>
            Directory.systemTemp.createTemp('unused'),
        minModelBytes: 1,
      );

  bool started = false;
  final Completer<void> finish = Completer<void>();
  final ValueNotifier<int> progress = ValueNotifier(0);

  @override
  bool get isDownloading => started && !finish.isCompleted;

  @override
  int get downloadPercent => progress.value;

  @override
  ValueListenable<int> get downloadProgress => progress;

  @override
  Future<void> downloadModel({
    void Function(int percent)? onProgress,
    CancelToken? cancelToken,
  }) async {
    started = true;
    progress.value = 40;
    onProgress?.call(40);
    await finish.future;
    progress.value = 100;
    onProgress?.call(100);
  }
}
