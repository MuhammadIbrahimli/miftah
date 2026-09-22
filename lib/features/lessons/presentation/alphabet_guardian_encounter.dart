import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/audio/lesson_audio_cache.dart';
import '../../../core/feedback/audio_volume_binding.dart';
import '../../../core/feedback/ui_feedback.dart';
import '../../../core/theme/app_theme.dart';
import '../data/guardian_encounter_repository.dart';
import '../domain/models/guardian_encounter.dart';
import '../domain/models/quiz_question.dart';

/// Каждая поза хранится отдельным холстом.  Нельзя вырезать героя сдвигом
/// общей полосы: на узких экранах это показывает руки и ноги соседней позы.
const _poseAssets = <String, String>{
  'enter': 'assets/images/mascot/cartographer_pose_welcome_clean.png',
  'welcome': 'assets/images/mascot/cartographer_pose_welcome_clean.png',
  'invite': 'assets/images/mascot/cartographer_pose_invite_clean.png',
  'thinking': 'assets/images/mascot/cartographer_pose_thinking_clean.png',
  'help': 'assets/images/mascot/cartographer_pose_thinking_clean.png',
  'success': 'assets/images/mascot/cartographer_pose_success_clean.png',
  'guide': 'assets/images/mascot/cartographer_pose_invite_clean.png',
};

/// Полноэкранная встреча перед новым уроком: герой остаётся в кадре,
/// а разблокировку подтверждает только сервер.
class AlphabetGuardianEncounterScreen extends ConsumerStatefulWidget {
  const AlphabetGuardianEncounterScreen({required this.childId, this.initialEncounter, super.key});
  final String childId;
  final GuardianEncounter? initialEncounter;

  @override
  ConsumerState<AlphabetGuardianEncounterScreen> createState() => _AlphabetGuardianEncounterScreenState();
}

class _AlphabetGuardianEncounterScreenState extends ConsumerState<AlphabetGuardianEncounterScreen> with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _exit;
  late final AnimationController _idle;
  late final AudioPlayer _voicePlayer;
  Timer? _typeTimer;
  GuardianEncounter? _encounter;
  Object? _loadError;
  _SceneStep _step = _SceneStep.loading;
  GuardianLine? _line;
  String _typedText = '';
  int _introIndex = 0;
  int _questionIndex = 0;
  List<QuizQuestion> _round = const [];
  final Map<String, GuardianAttemptAnswer> _answers = {};
  final Set<String> _locallyCorrect = {};
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    _exit = AnimationController(vsync: this, duration: const Duration(milliseconds: 580));
    _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
      ..repeat(reverse: true);
    _voicePlayer = AudioPlayer();
    bindAudioPlayerVolume(ref, _voicePlayer);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_load());
    });
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _entrance.dispose();
    _exit.dispose();
    _idle.dispose();
    unawaited(_voicePlayer.dispose());
    super.dispose();
  }

  bool get _animationsAllowed => !MediaQuery.disableAnimationsOf(context);

  Future<void> _load() async {
    try {
      final encounter = widget.initialEncounter ?? await ref.read(guardianEncounterRepositoryProvider).getEncounter(childId: widget.childId, moduleId: 'alphabet');
      if (!mounted) return;
      if (encounter.progress.passed) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() { _encounter = encounter; _step = _SceneStep.intro; });
      _setLine(encounter.line('greeting'));
      if (_animationsAllowed) {
        _entrance.forward();
      } else {
        _entrance.value = 1;
      }
    } on Object catch (error) {
      if (mounted) setState(() => _loadError = error);
    }
  }

  void _setLine(GuardianLine? line) {
    _typeTimer?.cancel();
    setState(() { _line = line; _typedText = _animationsAllowed ? '' : (line?.text ?? ''); });
    if (line == null) return;
    unawaited(_playVoice(line.audioFile));
    if (!_animationsAllowed) return;
    var length = 0;
    _typeTimer = Timer.periodic(const Duration(milliseconds: 23), (timer) {
      if (!mounted || _line != line) { timer.cancel(); return; }
      length += 1;
      setState(() => _typedText = line.text.substring(0, math.min(length, line.text.length)));
      if (length >= line.text.length) timer.cancel();
    });
  }

  Future<void> _playVoice(String? audioFile) async {
    final file = audioFile?.trim() ?? '';
    if (file.isEmpty) return;
    try {
      final source = await ref.read(lessonAudioCacheProvider).sourceFor(file);
      await _voicePlayer.setAudioSource(source);
      await _voicePlayer.play();
    } on Object {
      // Озвучка — необязательное усиление, а не условие игры.
    }
  }

  void _continueDialogue() {
    final line = _line;
    if (line != null && _typedText.length < line.text.length) {
      _typeTimer?.cancel();
      setState(() => _typedText = line.text);
      return;
    }
    final encounter = _encounter;
    if (encounter == null) return;
    if (_step == _SceneStep.intro) {
      final intros = [encounter.line('greeting'), encounter.line('purpose')].whereType<GuardianLine>().toList();
      if (_introIndex + 1 < intros.length) { _introIndex += 1; _setLine(intros[_introIndex]); } else { _startRound(encounter.questions); }
    } else if (_step == _SceneStep.feedback) {
      _advanceQuestion();
    } else if (_step == _SceneStep.retry) {
      _startRound(_round);
    } else if (_step == _SceneStep.success) {
      unawaited(_leaveForLesson());
    }
  }

  void _startRound(List<QuizQuestion> questions) {
    final playable = questions.where((question) => question.isPlayable).toList();
    if (playable.length < 3) { setState(() => _loadError = StateError('Недостаточно заданий')); return; }
    setState(() { _round = playable; _questionIndex = 0; _answers.clear(); _locallyCorrect.clear(); _step = _SceneStep.question; });
    _setQuestionLine();
  }

  void _setQuestionLine() {
    final encounter = _encounter;
    if (encounter == null || _round.isEmpty) return;
    final question = _round[_questionIndex];
    final base = encounter.line(_questionLineKey(question)) ??
        encounter.line('question_intro');
    _setLine(GuardianLine(
      key: 'question-${question.id}',
      text: '${base?.text ?? 'Посмотри внимательно.'}\n\n${question.questionText}',
      pose: base?.pose ?? 'invite',
      audioFile: question.hasQuestionAudio ? question.questionAudio : base?.audioFile,
      order: question.order,
    ));
  }

  String _questionLineKey(QuizQuestion question) {
    if (question.isDragMatch) return 'question_match';
    if (_questionIndex == 0) return 'question_first';
    if (_questionIndex == _round.length - 1) return 'question_last';
    return 'question_next';
  }

  void _answerChoice(QuizQuestion question, String answer) {
    if (_step != _SceneStep.question || _submitting) return;
    final correct = answer == question.correctAnswer;
    _answers[question.id] = GuardianAttemptAnswer(questionId: question.id, answer: answer);
    if (correct) _locallyCorrect.add(question.id);
    unawaited(uiFeedbackOf(context)?.quizAnswerSelected(isCorrect: correct));
    setState(() => _step = _SceneStep.feedback);
    _setLine(_encounter?.line(correct ? 'correct' : 'help'));
  }

  void _answerMatches(QuizQuestion question, List<QuizMatchPair> pairs) {
    if (_step != _SceneStep.question || _submitting) return;
    final expected = {...question.matchPairs.map((item) => '${item.item}|${item.target}')};
    final actual = {...pairs.map((item) => '${item.item}|${item.target}')};
    final correct = expected.isNotEmpty && expected.length == actual.length && expected.containsAll(actual);
    _answers[question.id] = GuardianAttemptAnswer(questionId: question.id, matchPairs: pairs);
    if (correct) _locallyCorrect.add(question.id);
    unawaited(uiFeedbackOf(context)?.quizAnswerSelected(isCorrect: correct));
    setState(() => _step = _SceneStep.feedback);
    _setLine(_encounter?.line(correct ? 'correct' : 'help'));
  }

  void _advanceQuestion() {
    if (_questionIndex + 1 < _round.length) {
      setState(() { _questionIndex += 1; _step = _SceneStep.question; });
      _setQuestionLine();
    } else {
      unawaited(_submitRound());
    }
  }

  Future<void> _submitRound() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final result = await ref.read(guardianEncounterRepositoryProvider).submitAttempt(
        childId: widget.childId,
        moduleId: 'alphabet',
        answers: _round.map((question) => _answers[question.id] ?? GuardianAttemptAnswer(questionId: question.id)).toList(),
      );
      if (!mounted) return;
      if (result.passed) {
        setState(() { _step = _SceneStep.success; _submitting = false; });
        unawaited(uiFeedbackOf(context)?.celebrate());
        _setLine(_encounter?.line('opened'));
        return;
      }
      final byId = {for (final item in _round) item.id: item};
      final retry = [for (final id in result.incorrectQuestionIds) if (byId[id] != null) byId[id]!, for (final item in _round) if (!result.incorrectQuestionIds.contains(item.id)) item];
      setState(() { _round = retry; _step = _SceneStep.retry; _submitting = false; });
      _setLine(_encounter?.line('retry'));
    } on Object {
      if (!mounted) return;
      setState(() { _submitting = false; _step = _SceneStep.networkError; });
      _setLine(const GuardianLine(key: 'connection', text: 'Я не смог отметить ответы на карте. Давай попробуем отправить их ещё раз.', pose: 'thinking', audioFile: null, order: 0));
    }
  }

  Future<void> _leaveForLesson() async {
    if (_animationsAllowed) await _exit.forward();
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) return _EncounterError(onBack: () => Navigator.of(context).pop(false));
    final encounter = _encounter;
    if (encounter == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final question = _round.isEmpty || _questionIndex >= _round.length ? null : _round[_questionIndex];
    return Scaffold(body: AnimatedBuilder(
      animation: Listenable.merge([_entrance, _exit, _idle]),
      builder: (context, _) => Opacity(
        opacity: 1 - (_exit.value * .92),
        child: Transform.translate(
          offset: Offset(_exit.value * MediaQuery.sizeOf(context).width, 0),
          child: _EncounterScene(
            line: _line, typedText: _typedText, step: _step, question: question,
            filledTiles: _locallyCorrect.length, totalTiles: _round.length, characterEntrance: _entrance.value, characterIdle: _idle.value,
            onDialogueTap: _continueDialogue, onBack: () => Navigator.of(context).pop(false),
            onChoice: question == null ? null : (answer) => _answerChoice(question, answer),
            onMatch: question == null ? null : (pairs) => _answerMatches(question, pairs), onRetryNetwork: _submitRound,
          ),
        ),
      ),
    ));
  }
}

enum _SceneStep { loading, intro, question, feedback, retry, success, networkError }

class _EncounterScene extends StatelessWidget {
  const _EncounterScene({required this.line, required this.typedText, required this.step, required this.question, required this.filledTiles, required this.totalTiles, required this.characterEntrance, required this.characterIdle, required this.onDialogueTap, required this.onBack, required this.onChoice, required this.onMatch, required this.onRetryNetwork});
  final GuardianLine? line;
  final String typedText;
  final _SceneStep step;
  final QuizQuestion? question;
  final int filledTiles, totalTiles;
  final double characterEntrance;
  final double characterIdle;
  final VoidCallback onDialogueTap, onBack, onRetryNetwork;
  final ValueChanged<String>? onChoice;
  final ValueChanged<List<QuizMatchPair>>? onMatch;

  @override
  Widget build(BuildContext context) {
    final pose = line?.pose ?? 'welcome';
    final isQuestion = question != null && step == _SceneStep.question;
    final isAction = step == _SceneStep.feedback ||
        step == _SceneStep.retry ||
        step == _SceneStep.success ||
        step == _SceneStep.networkError;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(builder: (context, constraints) {
      final isCompact = constraints.maxWidth < 420;
      final boardLeft = constraints.maxWidth * (isCompact ? .46 : .48);
      final boardBottom = isCompact ? 20.0 : 30.0;
      return Stack(children: [
        const Positioned.fill(child: CustomPaint(painter: _WorkshopPainter())),
        SafeArea(child: Stack(children: [
        Positioned(
          top: 12,
          left: 16,
          child: Semantics(
            button: true,
            label: 'Вернуться к урокам',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xfffdf8e9),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xffb89a65), width: 1.5),
                boxShadow: const [
                  BoxShadow(color: Color(0x2a263d2c), blurRadius: 0, offset: Offset(0, 3)),
                  BoxShadow(color: Color(0x1c263d2c), blurRadius: 8, offset: Offset(0, 5)),
                ],
              ),
              child: IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        Positioned(
          top: 18,
          right: 50,
          child: _MapTiles(filled: filledTiles, total: totalTiles),
        ),
        Positioned(
          left: 20,
          right: 20,
          top: 82,
          child: GestureDetector(
            onTap: onDialogueTap,
            child: _SpeechBubble(
              text: typedText,
              complete: line?.text == typedText,
              hint: _hintFor(step),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: isQuestion || isAction
                  ? Alignment.bottomLeft
                  : Alignment.bottomCenter,
              child: Transform.translate(
                offset: Offset(isQuestion || isAction ? -8 : 0, 0),
                child: Padding(
                  padding: EdgeInsets.only(bottom: isQuestion || isAction ? 14 : 18),
                  child: _CartographerArt(
                    pose: pose,
                    entrance: characterEntrance,
                    idle: reduceMotion ? 0 : characterIdle,
                    compact: isQuestion || isAction,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (isQuestion)
          Positioned(
            left: boardLeft,
            right: 14,
            bottom: boardBottom,
            child: _SceneEntrance(
              enabled: !reduceMotion,
              child: _QuestionTable(
                child: question!.isDragMatch
                    ? _DragMatchBoard(question: question!, onComplete: onMatch!)
                    : _LostLetterTiles(
                        question: question!,
                        onChosen: onChoice!,
                      ),
              ),
            ),
          ),
        if (step == _SceneStep.feedback ||
            step == _SceneStep.retry ||
            step == _SceneStep.success)
          Positioned(
            left: boardLeft + 6,
            right: 14,
            bottom: isCompact ? 74 : 92,
            child: _SceneEntrance(
              enabled: !reduceMotion,
              child: _WoodActionTile(
                label: step == _SceneStep.success ? 'Путь открыт' : 'Дальше',
                icon: step == _SceneStep.success
                    ? Icons.arrow_forward_rounded
                    : Icons.touch_app_rounded,
                onTap: onDialogueTap,
              ),
            ),
          ),
        if (step == _SceneStep.networkError)
          Positioned(
            left: boardLeft,
            right: 14,
            bottom: isCompact ? 74 : 92,
            child: _SceneEntrance(
              enabled: !reduceMotion,
              child: _WoodActionTile(
                label: 'Попробовать ещё раз',
                icon: Icons.refresh_rounded,
                onTap: onRetryNetwork,
              ),
            ),
          ),
      ])),
    ]);
    });
  }
  String _hintFor(_SceneStep step) => switch (step) { _SceneStep.intro => 'Коснись, чтобы продолжить', _SceneStep.question => 'Выбери плитку', _ => '' };
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text, required this.complete, required this.hint});
  final String text, hint;
  final bool complete;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xfffffdf4), Color(0xfff7eed8)],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xffa77b43), width: 2),
      boxShadow: const [
        BoxShadow(color: Color(0x241d3528), blurRadius: 0, offset: Offset(0, 4)),
        BoxShadow(color: Color(0x141d3528), blurRadius: 16, offset: Offset(0, 8)),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const Row(children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xffdce8d2),
              borderRadius: BorderRadius.all(Radius.circular(7)),
            ),
            child: Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.explore_rounded, size: 13, color: Color(0xff527342)),
            ),
          ),
          SizedBox(width: 7),
          Text('ПРОВОДНИК ТРОПЫ', style: TextStyle(fontFamily: 'Fredoka', fontSize: 11, letterSpacing: .7, fontWeight: FontWeight.w700, color: Color(0xff527342))),
          Spacer(),
          DecoratedBox(
            decoration: BoxDecoration(color: Color(0xffffeeb4), borderRadius: BorderRadius.all(Radius.circular(6))),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Text('ИСТОРИЯ', style: TextStyle(fontFamily: 'Fredoka', fontSize: 8, letterSpacing: .45, fontWeight: FontWeight.w700, color: Color(0xff8c6d37))),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Text(text, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 17, height: 1.27, color: Color(0xff274632), fontWeight: FontWeight.w600)),
        if (complete && hint.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(hint, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 12, color: Color(0xff837149))),
        ],
      ]),
    ),
  );
}

class _SceneEntrance extends StatelessWidget {
  const _SceneEntrance({required this.enabled, required this.child});
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: enabled ? const Duration(milliseconds: 360) : Duration.zero,
    curve: Curves.easeOutCubic,
    tween: Tween<double>(begin: 0, end: 1),
    child: child,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 14 * (1 - value)),
        child: Transform.scale(
          scale: .96 + (.04 * value),
          alignment: Alignment.bottomCenter,
          child: child,
        ),
      ),
    ),
  );
}

class _CartographerArt extends StatelessWidget {
  const _CartographerArt({
    required this.pose,
    required this.entrance,
    required this.idle,
    required this.compact,
  });
  final String pose;
  final double entrance;
  final double idle;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final asset = _poseAssets[pose] ?? _poseAssets['welcome']!;
    return Transform.translate(
      offset: Offset(90 * (1 - entrance), 25 * (1 - entrance) - (idle * 4)),
      child: Opacity(
        opacity: entrance,
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 480),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          child: Semantics(
            key: ValueKey(pose),
            image: true,
            label: 'Проводник Буквенной тропы',
            child: SizedBox(
              width: compact ? 196 : 304,
              height: compact ? 320 : 410,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    bottom: 5,
                    child: Container(
                      width: compact ? 116 : 176,
                      height: compact ? 12 : 17,
                      decoration: BoxDecoration(
                        color: const Color(0x352f2a20),
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: const [
                          BoxShadow(color: Color(0x252f2a20), blurRadius: 10),
                        ],
                      ),
                    ),
                  ),
                  Image.asset(
                    asset,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapTiles extends StatelessWidget {
  const _MapTiles({required this.filled, required this.total});
  final int filled, total;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xfffbf8ed), Color(0xffe6ecd9)],
      ),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xff95a887)),
      boxShadow: const [
        BoxShadow(color: Color(0x1e263d2c), blurRadius: 8, offset: Offset(0, 4)),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 8, 7),
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.route_rounded, size: 13, color: Color(0xff547143)),
          SizedBox(width: 4),
          Text('ТВОЙ ПУТЬ', style: TextStyle(fontFamily: 'Fredoka', fontSize: 10, letterSpacing: .5, color: Color(0xff547143), fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 4),
        Row(children: List.generate(total, (index) {
          final placed = index < filled;
          final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 480);
          return AnimatedScale(
            duration: duration,
            curve: Curves.easeOutBack,
            scale: placed ? 1 : .78,
            child: AnimatedContainer(
              duration: duration,
              margin: const EdgeInsets.only(left: 4),
              width: 20,
              height: 25,
              decoration: BoxDecoration(
                gradient: placed
                    ? const LinearGradient(colors: [Color(0xffffe58d), Color(0xffc9952e)], begin: Alignment.topCenter, end: Alignment.bottomCenter)
                    : const LinearGradient(colors: [Color(0xfffff3d0), Color(0xffe6d29f)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: placed ? const Color(0xff8b692a) : const Color(0xffc7a96c)),
                boxShadow: const [BoxShadow(color: Color(0x24283e2e), offset: Offset(0, 2))],
              ),
              child: placed ? const Icon(Icons.check_rounded, size: 15, color: Color(0xff35533a)) : null,
            ),
          );
        })),
      ]),
    ),
  );
}

class _QuestionTable extends StatelessWidget {
  const _QuestionTable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xfffff8e8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xff597244), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x3d263d2c), blurRadius: 0, offset: Offset(0, 5)),
          BoxShadow(color: Color(0x1f263d2c), blurRadius: 15, offset: Offset(0, 10)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xffdfe8d4),
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: Row(
                  children: [
                    Icon(Icons.push_pin_rounded, size: 15, color: Color(0xff53703f)),
                    SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Потерянные плитки',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xff35533a),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xfffff5d4),
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        child: Text(
                          'ЗАДАНИЕ',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 8,
                            letterSpacing: .45,
                            fontWeight: FontWeight.w700,
                            color: Color(0xff826832),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 5),
            const Divider(
              height: 1,
              thickness: 1,
              color: Color(0x33947445),
            ),
            const SizedBox(height: 9),
            child,
          ],
        ),
      ),
    );
  }
}

class _LostLetterTiles extends StatelessWidget {
  const _LostLetterTiles({required this.question, required this.onChosen});
  final QuizQuestion question;
  final ValueChanged<String> onChosen;
  @override
  Widget build(BuildContext context) {
    final options = <String>{question.correctAnswer, ...question.wrongAnswers}.toList()..sort();
    // Порядок плиток не меняется, пока проводник печатает реплику.
    final correctPosition = question.id.codeUnits.fold<int>(0, (sum, unit) => sum + unit) % options.length;
    options.remove(question.correctAnswer);
    options.insert(correctPosition, question.correctAnswer);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = math
            .max(68.0, math.min(104.0, (constraints.maxWidth - 8) / 2))
            .toDouble();
        return Wrap(
          alignment: WrapAlignment.center,
          runSpacing: 8,
          spacing: 8,
          children: [
            for (final option in options)
              _LetterTile(
                label: option,
                width: tileWidth,
                onTap: () => onChosen(option),
              ),
          ],
        );
      },
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.label, required this.onTap, this.width = 102});
  final String label;
  final VoidCallback onTap;
  final double width;
  @override
  Widget build(BuildContext context) => Semantics(button: true, label: 'Плитка: $label', child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15), child: Ink(
    width: width, height: 70, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xfffff5d4), Color(0xffffdf94)]), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xffb8853c), width: 2), boxShadow: const [BoxShadow(color: Color(0x34283e2e), offset: Offset(0, 3))]),
    child: Stack(children: [
      Positioned(left: 10, right: 10, top: 7, child: Container(height: 1, decoration: BoxDecoration(color: const Color(0x80ffffff), borderRadius: BorderRadius.circular(1)))),
      Center(child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontFamily: label.length <= 2 ? 'Amiri' : 'Fredoka', fontSize: label.length <= 2 ? 38 : 16, fontWeight: FontWeight.w700, color: const Color(0xff284d38)))),
    ]),
  )));
}

class _WoodActionTile extends StatelessWidget {
  const _WoodActionTile({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(button: true, label: label, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17), child: Ink(
    height: 60, decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xff638857), Color(0xff385e3b)]), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xff294a31), width: 2), boxShadow: const [BoxShadow(color: Color(0xff263d2c), blurRadius: 0, offset: Offset(0, 5)), BoxShadow(color: Color(0x20263d2c), blurRadius: 12, offset: Offset(0, 8))]),
    child: Stack(children: [
      Positioned(left: 13, right: 13, top: 7, child: Container(height: 1, decoration: BoxDecoration(color: const Color(0x70ffffff), borderRadius: BorderRadius.circular(1)))),
      Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: const Color(0xfffff7df)), const SizedBox(width: 8), Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Fredoka', color: Color(0xfffff7df), fontSize: 15, fontWeight: FontWeight.w700)))])),
    ]),
  )));
}

class _DragMatchBoard extends StatefulWidget {
  const _DragMatchBoard({required this.question, required this.onComplete});
  final QuizQuestion question;
  final ValueChanged<List<QuizMatchPair>> onComplete;
  @override
  State<_DragMatchBoard> createState() => _DragMatchBoardState();
}
class _DragMatchBoardState extends State<_DragMatchBoard> {
  final Map<String, String> _matched = {};
  @override
  Widget build(BuildContext context) {
    final pairs = widget.question.matchPairs;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (final pair in pairs)
        DragTarget<String>(
          onAcceptWithDetails: (details) {
            setState(() => _matched[pair.target] = details.data);
            if (_matched.length == pairs.length) {
              widget.onComplete([
                for (final item in pairs)
                  QuizMatchPair(
                    item: _matched[item.target] ?? '',
                    target: item.target,
                  ),
              ]);
            }
          },
          builder: (context, _, _) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xfffff4d5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xffbf9553)),
            ),
            child: Row(children: [
              Expanded(
                child: Text(
                  _matched[pair.target] ?? 'Перетащи плитку',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    color: _matched.containsKey(pair.target)
                        ? const Color(0xff2b543b)
                        : const Color(0xff856e49),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xffdce8d2),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(pair.target, style: const TextStyle(fontFamily: 'Fredoka', color: Color(0xff35533a), fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final pair in pairs.where((pair) => !_matched.containsValue(pair.item)))
            Draggable<String>(
              data: pair.item,
              feedback: Material(
                color: Colors.transparent,
                child: _LetterTile(label: pair.item, width: 72, onTap: () {}),
              ),
              childWhenDragging: const SizedBox(width: 72, height: 70),
              child: _LetterTile(label: pair.item, width: 72, onTap: () {}),
            ),
        ],
      ),
    ]);
  }
}

class _WorkshopPainter extends CustomPainter {
  const _WorkshopPainter();
  @override
  void paint(Canvas canvas, Size size) {
    // Мягкая глубина стены: это остаётся мультяшной иллюстрацией, но уже не
    // плоской заливкой. Все материалы нарисованы в коде, чтобы не расходиться
    // с пропорциями экрана на телефонах.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffedf1e6), Color(0xffcfdcc9)],
          stops: [0, 1],
        ).createShader(Offset.zero & size),
    );

    // Большой лист карты отделяет историю от интерфейса приложения.
    final mapRect = RRect.fromRectAndRadius(
      // Карта начинается ниже реплики: её двойная бумажная рамка не должна
      // проходить за заголовком проводника и выглядеть как лишняя полоска.
      Rect.fromLTWH(14, size.height * .25, size.width - 28, size.height * .40),
      const Radius.circular(28),
    );
    final mapPath = Path()..addRRect(mapRect);
    canvas.drawShadow(mapPath, const Color(0x452c3a2b), 15, false);
    canvas.drawRRect(
      mapRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xfffffbef), Color(0xffebdfbf)],
        ).createShader(mapRect.outerRect),
    );
    canvas.drawRRect(
      mapRect,
      Paint()
        ..color = const Color(0xffa88a58)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final innerMap = mapRect.deflate(9);
    canvas.drawRRect(
      innerMap,
      Paint()
        ..color = const Color(0x4c9e8155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Небольшие волокна бумаги делают поверхность живой только при близком
    // рассмотрении: они не должны превращаться в отдельный узор.
    final fiber = Paint()
      ..color = const Color(0x176f5734)
      ..strokeWidth = .8
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 25; index += 1) {
      final x = mapRect.left + 30 + ((index * 41.0) % (mapRect.width - 60));
      final y = mapRect.top + 104 + ((index * 53.0) % (mapRect.height - 142));
      canvas.drawLine(Offset(x, y), Offset(x + 9, y - 2), fiber);
    }

    final grid = Paint()
      ..color = const Color(0x16917543)
      ..strokeWidth = 1;
    for (var x = mapRect.left + 28; x < mapRect.right - 20; x += 34) {
      canvas.drawLine(Offset(x, mapRect.top + 118), Offset(x, mapRect.bottom - 32), grid);
    }
    for (var y = mapRect.top + 132; y < mapRect.bottom - 25; y += 30) {
      canvas.drawLine(Offset(mapRect.left + 22, y), Offset(mapRect.right - 22, y), grid);
    }

    // Едва заметные линии рельефа добавляют карте глубину, но не спорят с
    // текстом и заданиями.
    final contour = Paint()
      ..color = const Color(0x1f6a8b6e)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var index = 0; index < 3; index += 1) {
      final y = mapRect.top + 174 + (index * 44);
      final contourPath = Path()
        ..moveTo(mapRect.left + 34, y)
        ..cubicTo(
          mapRect.left + 94,
          y - 19,
          mapRect.left + 144,
          y + 23,
          mapRect.left + 203,
          y + 3,
        )
        ..cubicTo(
          mapRect.left + 248,
          y - 12,
          mapRect.right - 68,
          y + 13,
          mapRect.right - 32,
          y - 4,
        );
      canvas.drawPath(contourPath, contour);
    }

    // Три ненавязчивые кнопки-крепления подчёркивают, что это физическая карта.
    for (final point in [
      Offset(mapRect.left + 22, mapRect.top + 24),
      Offset(mapRect.right - 22, mapRect.top + 24),
      Offset(mapRect.right - 22, mapRect.bottom - 24),
    ]) {
      canvas.drawCircle(point, 5, Paint()..color = const Color(0xffd6b96f));
      canvas.drawCircle(
        point,
        5,
        Paint()
          ..color = const Color(0xff8f7040)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(point - const Offset(1.4, 1.5), 1.1, Paint()..color = const Color(0x99fff8d9));
    }

    // Тонкая линия маршрута на карте: она задаёт тему букв, но не становится
    // огромной дорогой под ногами героя.
    final route = Path()
      ..moveTo(size.width * .20, size.height * .43)
      ..cubicTo(
        size.width * .36,
        size.height * .36,
        size.width * .58,
        size.height * .54,
        size.width * .79,
        size.height * .43,
      );
    final routePaint = Paint()
      ..color = const Color(0xff9e7b45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final metric in route.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 17) {
        final dashEnd = math.min(distance + 8.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, dashEnd), routePaint);
      }
    }

    // Это не абстрактные кружки, а три станции маршрута. Номер сообщает,
    // что ребёнок движется по урокам, а маленький флажок — направление пути.
    final routeStops = <MapEntry<Offset, String>>[
      MapEntry(Offset(size.width * .23, size.height * .42), '1'),
      MapEntry(Offset(size.width * .49, size.height * .46), '2'),
      MapEntry(Offset(size.width * .76, size.height * .43), '3'),
    ];
    for (final stop in routeStops) {
      final point = stop.key;
      final flag = Path()
        ..moveTo(point.dx + 13, point.dy - 17)
        ..lineTo(point.dx + 27, point.dy - 12)
        ..lineTo(point.dx + 13, point.dy - 7)
        ..close();
      canvas.drawPath(flag, Paint()..color = const Color(0xff557a4b));
      canvas.drawLine(
        Offset(point.dx + 13, point.dy - 17),
        Offset(point.dx + 13, point.dy + 9),
        Paint()
          ..color = const Color(0xff557a4b)
          ..strokeWidth = 2,
      );
      final stopRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: point, width: 28, height: 28),
        const Radius.circular(9),
      );
      canvas.drawRRect(stopRect, Paint()..color = const Color(0xffffecb6));
      canvas.drawRRect(
        stopRect,
        Paint()
          ..color = const Color(0xff8d6d39)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final label = TextPainter(
        text: TextSpan(
          text: stop.value,
          style: const TextStyle(
            color: Color(0xff35533a),
            fontFamily: 'Fredoka',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(
        canvas,
        point - Offset(label.width / 2, label.height / 2 + 1),
      );
    }

    // Нижняя часть — настоящий стол проводника. На нём естественно лежат
    // плитки и кнопка, а не висят поверх случайного пейзажа.
    final deskTop = size.height * .67;
    final deskRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(-16, deskTop, size.width + 32, size.height - deskTop + 18),
      const Radius.circular(24),
    );
    canvas.drawRRect(
      deskRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffd6a46a), Color(0xffa66a3e)],
        ).createShader(deskRect.outerRect),
    );
    canvas.drawLine(
      Offset(0, deskTop + 9),
      Offset(size.width, deskTop + 9),
      Paint()
        ..color = const Color(0xff875232)
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      Offset(0, deskTop + 13),
      Offset(size.width, deskTop + 13),
      Paint()
        ..color = const Color(0x75ffe2a8)
        ..strokeWidth = 1,
    );
    for (var index = 0; index < 4; index += 1) {
      final y = deskTop + 32 + (index * 42);
      final grain = Path()
        ..moveTo(-12, y)
        ..cubicTo(
          size.width * .24,
          y - 9,
          size.width * .57,
          y + 10,
          size.width + 12,
          y - 6,
        );
      canvas.drawPath(
        grain,
        Paint()
          ..color = const Color(0x3441281b)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke,
      );
    }

    // Два почти незаметных сучка завершают материал стола, не превращая его
    // в рисованный орнамент.
    for (final center in [
      Offset(size.width * .09, deskTop + 74),
      Offset(size.width * .90, deskTop + 122),
    ]) {
      final knot = Rect.fromCenter(center: center, width: 24, height: 8);
      canvas.drawOval(knot, Paint()..color = const Color(0x2e5a311e));
      canvas.drawOval(
        knot.deflate(4),
        Paint()
          ..color = const Color(0x4a5a311e)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EncounterError extends StatelessWidget {
  const _EncounterError({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffdbe5c5),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.map_outlined, size: 52, color: AppColors.primary),
              const SizedBox(height: 14),
              Text(
                'Карта проводника пока не открылась. Вернись к урокам и попробуй чуть позже.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onBack,
                child: const Text('Вернуться к урокам'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
