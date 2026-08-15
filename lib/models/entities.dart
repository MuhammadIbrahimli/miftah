typedef Json = Map<String, dynamic>;

String _string(dynamic value, [String fallback = '']) =>
    value?.toString() ?? fallback;
int _int(dynamic value, [int fallback = 0]) =>
    value is int ? value : int.tryParse(_string(value)) ?? fallback;
bool _bool(dynamic value, [bool fallback = false]) =>
    value is bool ? value : value == 1 || value == '1' || value == 'true';
DateTime? _date(dynamic value) =>
    value == null ? null : DateTime.tryParse(_string(value));
List<Json> _objects(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];

class Parent {
  const Parent({
    required this.id,
    required this.subscriptionStatus,
    required this.name,
    required this.email,
    this.createdAt,
    this.updatedAt,
  });
  final String id;
  final String subscriptionStatus;
  final String name;
  final String email;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  factory Parent.fromJson(Json json) => Parent(
    id: _string(json['id']),
    subscriptionStatus: _string(json['subscription_status'], 'free'),
    name: _string(json['name']),
    email: _string(json['email']),
    createdAt: _date(json['created_at']),
    updatedAt: _date(json['updated_at']),
  );
}

class Child {
  const Child({
    required this.id,
    required this.parentId,
    required this.name,
    required this.age,
    required this.avatarId,
    required this.avatarUrl,
    required this.hasPin,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalPoints,
    this.lastActivityDate,
    this.createdAt,
    this.updatedAt,
  });
  final String id;
  final String parentId;
  final String name;
  final int age;
  final String avatarId;
  final String avatarUrl;
  final bool hasPin;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActivityDate;
  final int totalPoints;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  int get level => totalPoints ~/ 100 + 1;
  factory Child.fromJson(Json json) => Child(
    id: _string(json['id']),
    parentId: _string(json['parent_id']),
    name: _string(json['name']),
    age: _int(json['age']),
    avatarId: _string(json['avatar_id']),
    avatarUrl: _string(json['avatar_url']),
    hasPin: _bool(json['has_pin']),
    currentStreak: _int(json['current_streak']),
    longestStreak: _int(json['longest_streak']),
    lastActivityDate: _date(json['last_activity_date']),
    totalPoints: _int(json['total_points']),
    createdAt: _date(json['created_at']),
    updatedAt: _date(json['updated_at']),
  );
  Json toJson() => {
    'id': id,
    'parent_id': parentId,
    'name': name,
    'age': age,
    'avatar_id': avatarId,
    'avatar_url': avatarUrl,
    'has_pin': hasPin,
    'current_streak': currentStreak,
    'longest_streak': longestStreak,
    'last_activity_date': lastActivityDate?.toIso8601String(),
    'total_points': totalPoints,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}

class LearningModule {
  const LearningModule({
    required this.id,
    required this.title,
    required this.order,
    required this.ageGroup,
    required this.lessons,
  });
  final String id;
  final String title;
  final int order;
  final String ageGroup;
  final List<Lesson> lessons;
  factory LearningModule.fromJson(Json json) => LearningModule(
    id: _string(json['id']),
    title: _string(json['title']),
    order: _int(json['order']),
    ageGroup: _string(json['age_group']),
    lessons: _objects(json['lessons']).map(Lesson.fromJson).toList()
      ..sort((a, b) => a.order.compareTo(b.order)),
  );
  Json toJson() => {
    'id': id,
    'title': title,
    'order': order,
    'age_group': ageGroup,
    'lessons': lessons.map((e) => e.toJson()).toList(),
  };
}

class Lesson {
  const Lesson({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.order,
    required this.status,
    required this.content,
  });
  final String id;
  final String moduleId;
  final String title;
  final int order;
  final String status;
  final Json content;
  bool get isApproved => status == 'approved';
  factory Lesson.fromJson(Json json) => Lesson(
    id: _string(json['id']),
    moduleId: _string(json['module_id']),
    title: _string(json['title']),
    order: _int(json['order']),
    status: _string(json['status']),
    content: json['content'] is Map
        ? Map<String, dynamic>.from(json['content'] as Map)
        : json,
  );
  Json toJson() => {
    'id': id,
    'module_id': moduleId,
    'title': title,
    'order': order,
    'status': status,
    'content': content,
  };
}

class LetterContent {
  const LetterContent({
    required this.id,
    required this.letter,
    required this.nameRu,
    required this.initial,
    required this.medial,
    required this.finalForm,
    required this.isolated,
    required this.audioFile,
  });
  final String id;
  final String letter;
  final String nameRu;
  final String initial;
  final String medial;
  final String finalForm;
  final String isolated;
  final String audioFile;
  factory LetterContent.fromJson(Json json) => LetterContent(
    id: _string(json['id']),
    letter: _string(json['letter']),
    nameRu: _string(json['name_ru']),
    initial: _string(json['form_initial']),
    medial: _string(json['form_medial']),
    finalForm: _string(json['form_final']),
    isolated: _string(json['form_isolated']),
    audioFile: _string(json['audio_file']),
  );
}

class Ayah {
  const Ayah({
    required this.id,
    required this.number,
    required this.arabicText,
    required this.transliteration,
    required this.translationRu,
    required this.audioFile,
    this.audioStartMs,
    this.audioEndMs,
  });
  final String id;
  final int number;
  final String arabicText;
  final String transliteration;
  final String translationRu;
  final String audioFile;
  final int? audioStartMs;
  final int? audioEndMs;
  factory Ayah.fromJson(Json json) => Ayah(
    id: _string(json['id']),
    number: _int(json['ayah_number']),
    arabicText: _string(json['arabic_text']),
    transliteration: _string(json['transliteration']),
    translationRu: _string(json['translation_ru']),
    audioFile: _string(json['audio_file']),
    audioStartMs: json['audio_start_ms'] == null
        ? null
        : _int(json['audio_start_ms']),
    audioEndMs: json['audio_end_ms'] == null
        ? null
        : _int(json['audio_end_ms']),
  );
}

class Dua {
  const Dua({
    required this.id,
    required this.title,
    required this.arabicText,
    required this.transliteration,
    required this.translationRu,
    required this.audioFile,
  });
  final String id;
  final String title;
  final String arabicText;
  final String transliteration;
  final String translationRu;
  final String audioFile;
  factory Dua.fromJson(Json json) => Dua(
    id: _string(json['id']),
    title: _string(json['title']),
    arabicText: _string(json['arabic_text']),
    transliteration: _string(json['transliteration']),
    translationRu: _string(json['translation_ru']),
    audioFile: _string(json['audio_file']),
  );
}

class StoryBlock {
  const StoryBlock({
    required this.id,
    required this.order,
    required this.type,
    required this.textContent,
    required this.imageRef,
    required this.imagePosition,
  });
  final String id;
  final int order;
  final String type;
  final String textContent;
  final String imageRef;
  final String imagePosition;
  factory StoryBlock.fromJson(Json json) => StoryBlock(
    id: _string(json['id']),
    order: _int(json['order']),
    type: _string(json['block_type']),
    textContent: _string(json['text_content']),
    imageRef: _string(json['image_ref']),
    imagePosition: _string(json['image_position'], 'center'),
  );
}

class StoryChapter {
  const StoryChapter({
    required this.id,
    required this.title,
    required this.order,
    required this.audioFile,
    required this.blocks,
  });
  final String id;
  final String title;
  final int order;
  final String audioFile;
  final List<StoryBlock> blocks;
  factory StoryChapter.fromJson(Json json) => StoryChapter(
    id: _string(json['id']),
    title: _string(json['title']),
    order: _int(json['order']),
    audioFile: _string(json['audio_file']),
    blocks: _objects(json['blocks']).map(StoryBlock.fromJson).toList()
      ..sort((a, b) => a.order.compareTo(b.order)),
  );
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.questionText,
    required this.type,
    required this.correctAnswer,
    required this.wrongAnswers,
    required this.matchPairs,
    required this.order,
  });
  final String id;
  final String questionText;
  final String type;
  final String correctAnswer;
  final List<String> wrongAnswers;
  final Map<String, String> matchPairs;
  final int order;
  bool get isValid =>
      questionText.isNotEmpty &&
      !questionText.contains('[TODO]') &&
      (type == 'drag_match'
          ? matchPairs.isNotEmpty
          : correctAnswer.isNotEmpty && !correctAnswer.contains('[TODO]'));
  factory QuizQuestion.fromJson(Json json) => QuizQuestion(
    id: _string(json['id']),
    questionText: _string(json['question_text']),
    type: _string(json['question_type']),
    correctAnswer: _string(json['correct_answer']),
    wrongAnswers: (json['wrong_answers'] as List? ?? const [])
        .map(_string)
        .where((e) => e.isNotEmpty && !e.contains('[TODO]'))
        .toList(),
    matchPairs: (json['match_pairs'] is Map
        ? (json['match_pairs'] as Map).map(
            (key, value) => MapEntry(_string(key), _string(value)),
          )
        : const {}),
    order: _int(json['order']),
  );
}

class Progress {
  const Progress({
    required this.id,
    required this.childId,
    required this.lessonId,
    required this.completed,
    required this.stars,
    this.completedAt,
    this.updatedAt,
  });
  final String id;
  final String childId;
  final String lessonId;
  final bool completed;
  final int stars;
  final DateTime? completedAt;
  final DateTime? updatedAt;
  factory Progress.fromJson(Json json) => Progress(
    id: _string(json['id']),
    childId: _string(json['child_id']),
    lessonId: _string(json['lesson_id']),
    completed: _bool(json['completed']),
    stars: _int(json['stars']).clamp(0, 3),
    completedAt: _date(json['completed_at']),
    updatedAt: _date(json['updated_at']),
  );
  Json toJson() => {
    'id': id,
    'child_id': childId,
    'lesson_id': lessonId,
    'completed': completed,
    'stars': stars,
    'completed_at': completedAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}

class Badge {
  const Badge({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.iconName,
    required this.earned,
    this.earnedAt,
  });
  final String id;
  final String code;
  final String title;
  final String description;
  final String iconName;
  final bool earned;
  final DateTime? earnedAt;
  factory Badge.fromJson(Json json) => Badge(
    id: _string(json['id']),
    code: _string(json['code']),
    title: _string(json['title']),
    description: _string(json['description']),
    iconName: _string(json['icon_name']),
    earned: _bool(json['earned']),
    earnedAt: _date(json['earned_at']),
  );
}

int calculateStars({required int correct, required int total}) {
  if (total <= 0) return 3;
  final percentage = correct / total;
  if (percentage == 1) return 3;
  if (percentage >= .6) return 2;
  return 1;
}

bool isLessonUnlocked(
  Lesson lesson,
  List<Lesson> allLessons,
  Map<String, Progress> progress,
) {
  final ordered = allLessons.where((item) => item.isApproved).toList()
    ..sort((a, b) => a.order.compareTo(b.order));
  final index = ordered.indexWhere((item) => item.id == lesson.id);
  return index <= 0 || progress[ordered[index - 1].id]?.completed == true;
}
