/// Параметры энкодера Whisper и лимит генерации для коротких записей аятов.
///
/// Полный контекст whisper.cpp — 1500 фреймов на 30 секунд (50 фреймов/с).
/// `audioContext: 0` включает этот полный контекст, даже если запись короче.
library;

/// Частота PCM, которую ждёт whisper.cpp.
const int kWhisperSampleRate = 16000;

/// Максимум энкодера: 30 секунд = 1500 фреймов.
const int kWhisperMaxAudioContext = 1500;

/// Длительность полного контекста в секундах.
const int kWhisperChunkSeconds = 30;

/// Запас фреймов на свёртки энкодера (как в примерах whisper.cpp).
const int kWhisperAudioContextPad = 16;

/// Потолок токенов на сегмент: защита от зацикливания на тишине.
const int kWhisperMaxTokensPerSegment = 150;

/// Считает `audioContext` по числу сэмплов PCM 16 kHz.
///
/// Формула: `ceil(nSamples / 320) + 16`, ограничение 1…1500.
/// 320 сэмплов = один фрейм энкодера (hop 160 × stride 2).
int whisperAudioContextForPcm16k(int sampleCount) {
  if (sampleCount <= 0) {
    return 1;
  }
  final frames =
      (sampleCount * kWhisperMaxAudioContext +
          (kWhisperSampleRate * kWhisperChunkSeconds) -
          1) ~/
      (kWhisperSampleRate * kWhisperChunkSeconds);
  final padded = frames + kWhisperAudioContextPad;
  if (padded < 1) {
    return 1;
  }
  if (padded > kWhisperMaxAudioContext) {
    return kWhisperMaxAudioContext;
  }
  return padded;
}
