/// Путь к экрану урока по [moduleId] (короткий повтор SRS).
String? lessonRouteForModule({
  required String moduleId,
  required String childId,
  required String lessonId,
}) {
  return switch (moduleId) {
    'alphabet' => '/letter-lesson/$childId/$lessonId',
    'surahs' => '/surah-lesson/$childId/$lessonId',
    'prophets' || 'stories' => '/story-lesson/$childId/$lessonId',
    'dua' || 'duas' => '/dua-lesson/$childId/$lessonId',
    'god_names' => '/god-names-lesson/$childId/$lessonId',
    _ => null,
  };
}
