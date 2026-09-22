# Распознавание речи временно отключено

Функция проверки произношения временно исключена из production-сборок Flutter и Laravel.

- Flutter-реализация и её тесты сохранены в `archive/recitation-disabled/flutter/`.
- Laravel-реализация и тесты сохранены в `archive/recitation-disabled/backend/`.
- Отключённые API: `GET /api/v1/models/quran-whisper/download-url`, `GET /api/v1/models/quran-whisper/file` и `POST /api/v1/recitation/check`. Они не зарегистрированы, поэтому возвращают 404.
- Миграция и таблица `recitation_checks` сохранены; данные не изменялись.

Для восстановления перенесите архивированные файлы обратно в активные каталоги, верните маршруты и `config/speech.php`, добавьте обратно зависимости Flutter и платформенные разрешения, затем выполните соответствующие проверки Flutter и Laravel.
