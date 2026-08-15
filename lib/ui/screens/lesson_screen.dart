import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../models/entities.dart';
import '../../state/app_controller.dart';
import 'app_screens.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.summary});
  final Lesson summary;
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late final Future<Lesson?> detail;
  @override
  void initState() {
    super.initState();
    detail = context.read<AppController>().lessonDetail(widget.summary);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.summary.title)),
    body: FutureBuilder<Lesson?>(
      future: detail,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done)
          return const Center(child: CircularProgressIndicator());
        final lesson = snapshot.data;
        if (lesson == null || !lesson.isApproved)
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Этот урок временно недоступен.'),
            ),
          );
        return LessonBody(lesson: lesson);
      },
    ),
  );
}

class LessonBody extends StatelessWidget {
  const LessonBody({super.key, required this.lesson});
  final Lesson lesson;
  @override
  Widget build(BuildContext context) {
    final widgets = <Widget>[];
    final content = lesson.content;
    if (lesson.moduleId == 'alphabet') {
      for (final raw in objects(content['letters'] ?? content['data'])) {
        final x = LetterContent.fromJson(raw);
        if (x.letter.isNotEmpty)
          widgets.add(
            card([
              Text(
                x.letter,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 56),
              ),
              Text(
                x.nameRu,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${x.isolated}  ${x.initial}  ${x.medial}  ${x.finalForm}',
                textDirection: TextDirection.rtl,
              ),
              AudioButton(path: x.audioFile),
            ]),
          );
      }
    } else if (lesson.moduleId == 'surahs') {
      for (final raw in objects(content['ayahs'] ?? content['data'])) {
        final x = Ayah.fromJson(raw);
        if (x.arabicText.isNotEmpty)
          widgets.add(
            card([
              Text('Аят ${x.number}'),
              Text(
                x.arabicText,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 26),
              ),
              Text(x.transliteration),
              Text(x.translationRu),
              AudioButton(
                path: x.audioFile,
                startMs: x.audioStartMs,
                endMs: x.audioEndMs,
              ),
            ]),
          );
      }
    } else if (lesson.moduleId == 'dua') {
      for (final raw in objects(content['duas'] ?? content['data'])) {
        final x = Dua.fromJson(raw);
        if (x.arabicText.isNotEmpty)
          widgets.add(
            card([
              Text(
                x.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                x.arabicText,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 26),
              ),
              Text(x.transliteration),
              Text(x.translationRu),
              AudioButton(path: x.audioFile),
            ]),
          );
      }
    } else if (lesson.moduleId == 'prophets') {
      for (final raw in objects(content['chapters'] ?? content['data'])) {
        final chapter = StoryChapter.fromJson(raw);
        final blocks = <Widget>[
          Text(
            chapter.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ];
        if (context.read<AppController>().storyControlsVisible)
          blocks.add(AudioButton(path: chapter.audioFile));
        for (final b in chapter.blocks) {
          if (b.type == 'text') blocks.add(Text(b.textContent));
          if (b.type == 'image' && b.imageRef.isNotEmpty)
            blocks.add(RemoteImage(path: b.imageRef));
        }
        widgets.add(card(blocks));
      }
    }
    if (widgets.isEmpty)
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'В уроке пока нет обязательного содержимого. Он временно недоступен.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    final quiz = quizQuestions(content);
    widgets.add(const SizedBox(height: 18));
    widgets.add(
      FilledButton(
        onPressed: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => QuizScreen(lessonId: lesson.id, questions: quiz),
          ),
        ),
        child: Text(quiz.isEmpty ? 'Завершить урок' : 'Перейти к вопросам'),
      ),
    );
    return ListView(padding: const EdgeInsets.all(16), children: widgets);
  }

  Widget card(List<Widget> items) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items,
      ),
    ),
  );
}

class RemoteImage extends StatelessWidget {
  const RemoteImage({super.key, required this.path});
  final String path;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Image.network(
      context.read<AppController>().api.mediaUrl(path),
      errorBuilder: (_, __, ___) =>
          const Text('Изображение временно недоступно.'),
    ),
  );
}

class AudioButton extends StatefulWidget {
  const AudioButton({super.key, required this.path, this.startMs, this.endMs});
  final String path;
  final int? startMs;
  final int? endMs;
  @override
  State<AudioButton> createState() => _AudioButtonState();
}

class _AudioButtonState extends State<AudioButton> {
  final player = AudioPlayer();
  bool busy = false;
  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> play() async {
    final app = context.read<AppController>();
    if (widget.path.isEmpty || !app.soundEnabled) return;
    setState(() => busy = true);
    try {
      await player.setVolume(app.volume);
      await player.setUrl(app.api.mediaUrl(widget.path));
      if (widget.startMs != null)
        await player.seek(Duration(milliseconds: widget.startMs!));
      await player.play();
    } catch (_) {
      if (mounted)
        showFailure(
          context,
          const AppFailure(
            'Не удалось воспроизвести аудио. Читать урок можно без звука.',
          ),
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: busy || !context.watch<AppController>().soundEnabled
        ? null
        : play,
    icon: const Icon(Icons.volume_up_outlined),
    label: const Text('Слушать'),
  );
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.lessonId,
    required this.questions,
  });
  final String lessonId;
  final List<QuizQuestion> questions;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  int correct = 0;
  String? answer;
  bool saving = false;
  final matches = <String, String?>{};
  QuizQuestion get q => widget.questions[index];
  Future<void> submit() async {
    final isCorrect = q.type == 'drag_match'
        ? q.matchPairs.entries.every((e) => matches[e.key] == e.value)
        : answer == q.correctAnswer;
    if (isCorrect) correct++;
    if (index + 1 < widget.questions.length) {
      setState(() {
        index++;
        answer = null;
      });
    } else {
      await finish();
    }
  }

  Future<void> finish() async {
    setState(() => saving = true);
    try {
      final stars = calculateStars(
        correct: correct,
        total: widget.questions.length,
      );
      await context.read<AppController>().completeLesson(
        widget.lessonId,
        stars,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Урок завершён. Вы получили $stars звезды.')),
        );
        Navigator.popUntil(context, (r) => r.isFirst);
      }
    } catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty)
      return Scaffold(
        appBar: AppBar(title: const Text('Завершение урока')),
        body: Center(
          child: FilledButton(
            onPressed: saving ? null : finish,
            child: const Text('Сохранить прохождение — 3 звезды'),
          ),
        ),
      );
    final choices = [q.correctAnswer, ...q.wrongAnswers]..shuffle();
    final entries = q.matchPairs.entries.toList();
    return Scaffold(
      appBar: AppBar(
        title: Text('Вопрос ${index + 1} из ${widget.questions.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(q.questionText, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            if (q.type == 'drag_match')
              ...entries.map(
                (e) => DropdownButtonFormField<String>(
                  value: matches[e.key],
                  decoration: InputDecoration(labelText: e.key),
                  items: q.matchPairs.values
                      .toSet()
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => matches[e.key] = value),
                ),
              )
            else
              ...choices.map(
                (value) => OutlinedButton(
                  onPressed: () => setState(() => answer = value),
                  child: Text(value),
                ),
              ),
            const Spacer(),
            FilledButton(
              onPressed: saving || (q.type != 'drag_match' && answer == null)
                  ? null
                  : submit,
              child: Text(
                index + 1 == widget.questions.length ? 'Завершить' : 'Ответить',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<Map<String, dynamic>> objects(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];
List<QuizQuestion> quizQuestions(Map<String, dynamic> content) {
  final list = objects(
    content['quiz_questions'] ?? content['questions'],
  ).map(QuizQuestion.fromJson).where((q) => q.isValid).toList();
  list.sort((a, b) => a.order.compareTo(b.order));
  return list;
}
