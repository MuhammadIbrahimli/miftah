import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:miftah/core/audio/lesson_audio_cache.dart';
import 'package:miftah/core/config/env.dart';

void main() {
  late Directory dir;
  late List<String> downloads;
  late LessonAudioCache cache;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('miftah_lesson_audio_');
    downloads = <String>[];
    cache = LessonAudioCache(
      resolveDirectory: () async => dir,
      downloader: (url, dest) async {
        downloads.add(url.toString());
        await dest.writeAsBytes(List<int>.filled(16, 1));
      },
      maxFiles: 2,
      maxBytes: kLessonAudioMaxBytes,
    );
  });

  tearDown(() {
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  test('resolveUrl собирает URL из Env.mediaBaseUrl', () {
    expect(
      LessonAudioCache.resolveUrl('audio/alif.mp3'),
      '${Env.mediaBaseUrl}/audio/alif.mp3',
    );
    expect(
      LessonAudioCache.resolveUrl('/audio/ba.mp3'),
      '${Env.mediaBaseUrl}/audio/ba.mp3',
    );
    expect(
      LessonAudioCache.resolveUrl('https://cdn.example/a.mp3'),
      'https://cdn.example/a.mp3',
    );
  });

  test('cache hit не ходит в сеть', () async {
    await cache.ensureCached('audio/alif.mp3');
    expect(downloads, hasLength(1));

    final source = await cache.uriSourceFor('audio/alif.mp3');
    expect(downloads, hasLength(1));
    expect(source, isA<UriAudioSource>());
    expect(source.uri.scheme, 'file');
    expect(source.uri.toFilePath(), isNotEmpty);
  });

  test('повторный ensureCached не качает файл снова', () async {
    await cache.ensureCached('audio/alif.mp3');
    await cache.ensureCached('audio/alif.mp3');
    expect(downloads, hasLength(1));
  });

  test('LRU вытесняет самый старый файл при превышении maxFiles', () async {
    await cache.ensureCached('audio/a.mp3');
    await cache.ensureCached('audio/b.mp3');
    await cache.ensureCached('audio/c.mp3');

    expect(
      await cache.cachedFile(LessonAudioCache.resolveUrl('audio/a.mp3')),
      isNull,
    );
    expect(
      await cache.cachedFile(LessonAudioCache.resolveUrl('audio/b.mp3')),
      isNotNull,
    );
    expect(
      await cache.cachedFile(LessonAudioCache.resolveUrl('audio/c.mp3')),
      isNotNull,
    );
  });
}
