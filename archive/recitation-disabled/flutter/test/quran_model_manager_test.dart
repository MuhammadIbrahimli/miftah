import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/core/network/connectivity.dart';
import 'package:miftah/features/recitation/data/quran_model_manager.dart';
import 'package:miftah/features/recitation/domain/recitation_exceptions.dart';

void main() {
  late Directory tempDir;
  late _RecordingApi api;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('quran-model-test');
    api = _RecordingApi();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  QuranModelManager manager({
    QuranModelFileDownloader? downloader,
    ConnectivityService? connectivity,
    int minBytes = 8,
  }) {
    final dio = Dio()..interceptors.add(api);
    return QuranModelManager(
      apiClient: ApiClient(
        secureStorage: const FlutterSecureStorage(),
        dio: dio,
      ),
      connectivity: connectivity,
      documentsDirectory: () async => tempDir,
      downloader: downloader,
      minModelBytes: minBytes,
    );
  }

  test('isModelDownloaded ложь, пока файла нет', () async {
    expect(await manager().isModelDownloaded(), isFalse);
  });

  test('downloadModel сохраняет файл и отдаёт прогресс 0–100', () async {
    final percents = <int>[];
    final quran = manager(
      downloader:
          ({
            required url,
            required savePath,
            required onProgress,
            cancelToken,
          }) async {
            expect(url, 'https://example.test/model.bin');
            onProgress(50, 100);
            onProgress(100, 100);
            await File(savePath).writeAsString('ggml-model');
          },
    );

    await quran.downloadModel(onProgress: percents.add);

    expect(percents.first, 0);
    expect(percents.contains(50), isTrue);
    expect(percents.last, 100);
    expect(await quran.isModelDownloaded(), isTrue);
    expect(
      await File(await quran.localModelPath()).readAsString(),
      'ggml-model',
    );
    expect(api.paths, ['/models/quran-whisper/download-url']);
  });

  test('отмена загрузки удаляет частичный файл', () async {
    final token = CancelToken();
    final quran = manager(
      downloader:
          ({
            required url,
            required savePath,
            required onProgress,
            cancelToken,
          }) async {
            await File(savePath).writeAsString('partial');
            cancelToken!.cancel('user');
            throw DioException(
              requestOptions: RequestOptions(path: url),
              type: DioExceptionType.cancel,
            );
          },
    );

    await expectLater(
      quran.downloadModel(cancelToken: token),
      throwsA(
        isA<RecitationException>().having(
          (e) => e.kind,
          'kind',
          RecitationFailureKind.cancelled,
        ),
      ),
    );
    expect(await quran.isModelDownloaded(), isFalse);
  });

  test('нет интернета — RecitationFailureKind.network', () async {
    await expectLater(
      manager(connectivity: _OfflineConnectivity()).downloadModel(),
      throwsA(
        isA<RecitationException>().having(
          (e) => e.kind,
          'kind',
          RecitationFailureKind.network,
        ),
      ),
    );
    expect(api.paths, isEmpty);
  });

  test('повторный downloadModel присоединяется к уже идущей загрузке', () async {
    var downloads = 0;
    final gate = Completer<void>();
    final quran = manager(
      downloader:
          ({
            required url,
            required savePath,
            required onProgress,
            cancelToken,
          }) async {
            downloads++;
            onProgress(40, 100);
            await File(savePath).writeAsString('ggml-model');
            await gate.future;
            onProgress(100, 100);
          },
    );

    final first = quran.downloadModel();
    await Future<void>.delayed(Duration.zero);
    expect(quran.isDownloading, isTrue);

    final secondPercents = <int>[];
    final second = quran.downloadModel(onProgress: secondPercents.add);
    gate.complete();
    await Future.wait([first, second]);

    expect(downloads, 1);
    expect(secondPercents.contains(40), isTrue);
    expect(await quran.isModelDownloaded(), isTrue);
  });

  test('нехватка места — RecitationFailureKind.diskFull', () async {
    final quran = manager(
      downloader:
          ({
            required url,
            required savePath,
            required onProgress,
            cancelToken,
          }) async {
            throw const FileSystemException(
              'Cannot open file',
              '',
              OSError('No space left on device', 28),
            );
          },
    );

    await expectLater(
      quran.downloadModel(),
      throwsA(
        isA<RecitationException>().having(
          (e) => e.kind,
          'kind',
          RecitationFailureKind.diskFull,
        ),
      ),
    );
    expect(await quran.isModelDownloaded(), isFalse);
  });
}

class _RecordingApi extends Interceptor {
  final List<String> paths = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    paths.add(options.path);
    if (options.method == 'GET' &&
        options.path == '/models/quran-whisper/download-url') {
      handler.resolve(
        Response<Map<String, dynamic>>(
          requestOptions: options,
          statusCode: 200,
          data: {
            'data': {
              'url': 'https://example.test/model.bin',
              'expires_at': '2026-08-20T21:00:00+00:00',
              'version': 'areaz/whisper-small-for-quran',
              'filename': 'whisper-small-for-quran.bin',
              'sha256': null,
            },
          },
        ),
      );
      return;
    }
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: options, statusCode: 404),
      ),
    );
  }
}

class _OfflineConnectivity extends ConnectivityService {
  @override
  Future<bool> get isOnline async => false;
}
