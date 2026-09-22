import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/recitation/data/whisper_audio_context.dart';

void main() {
  test('короткая запись даёт контекст меньше полного 30-секундного', () {
    const oneSecond = kWhisperSampleRate;
    final ctx = whisperAudioContextForPcm16k(oneSecond);
    expect(ctx, lessThan(kWhisperMaxAudioContext));
    expect(ctx, 50 + kWhisperAudioContextPad);
  });

  test('двухсекундная запись не использует полный audioContext', () {
    final ctx = whisperAudioContextForPcm16k(kWhisperSampleRate * 2);
    expect(ctx, 100 + kWhisperAudioContextPad);
  });

  test('30 секунд ограничиваются максимумом энкодера', () {
    final ctx = whisperAudioContextForPcm16k(kWhisperSampleRate * 30);
    expect(ctx, kWhisperMaxAudioContext);
  });

  test('пустой буфер даёт минимальный контекст', () {
    expect(whisperAudioContextForPcm16k(0), 1);
  });
}
