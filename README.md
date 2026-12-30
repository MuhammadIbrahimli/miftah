# Miftah

<img src="assets/brand/miftah_logo_icon.png" width="96" alt="Miftah app icon">

Miftah is an Islamic learning app designed to help children build a foundation in their faith through short, interactive lessons. The app is written in Flutter, with a Russian-language interface for children and their parents.

**[Visit the Miftah website](https://getmiftah.vercel.app/)**

## Learning experience

- **Arabic alphabet:** explore letters through visual exercises, matching activities and audio.
- **Quran:** learn short surahs through guided lessons and listening exercises.
- **Stories of the prophets:** discover stories through illustrated lessons.
- **Duas and adhkar:** practice everyday supplications and remembrance.
- **Names of Allah:** explore the names in a dedicated learning module.
- **Achievements and progress:** track completed lessons, earn rewards and personalize the learning experience.

## For parents

Parents can manage child profiles, review learning progress, set screen-time limits, configure reminders, and manage parental security settings. Each child has a separate learning journey and progress record.

## Screenshots

Captured from the actual Flutter widgets at a 420 × 900 mobile-sized viewport using synthetic test fixtures. The app interface is in Russian; the child and parent data shown here are examples, not real user accounts.

| Learning dashboard | Arabic letter lesson | Parent dashboard |
| :---: | :---: | :---: |
| <img src="docs/screenshots/learning-dashboard.png" width="240" alt="Learning dashboard with daily goal and map"> | <img src="docs/screenshots/arabic-letter-lesson.png" width="240" alt="Interactive Arabic alphabet lesson"> | <img src="docs/screenshots/parent-dashboard.png" width="240" alt="Parent dashboard with progress and settings"> |

## Technology

| Area | Implementation |
| --- | --- |
| Application | Flutter and Dart |
| State management | Riverpod |
| Navigation | GoRouter |
| API client | Dio |
| Local data | Drift / SQLite |
| Authentication | Secure token storage |
| Audio | just_audio |
| Reminders | Flutter local notifications |

The application includes local caching and mechanisms for syncing progress and usage data when connected. Account and content functionality depends on the configured backend API. This repository contains the Flutter client; it is not a standalone backend deployment.

## Getting started

Install Flutter with Dart 3.12.2 or newer (within the Dart 3.x SDK constraint) and configure an Android emulator or a supported Flutter development device.

```bash
git clone https://github.com/MuhammadIbrahimli/miftah.git
cd miftah
flutter pub get
flutter run
```

The default API endpoint is configured in `lib/core/config.dart`. To connect to a compatible development API, override the endpoint at launch:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example --dart-define=APP_ENV=development
```

If you modify generated models or providers, regenerate their source files with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Quality checks

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --coverage
```

The GitHub Actions workflow runs formatting, static analysis and automated tests on pushes and pull requests to the main and develop branches. The test suite includes lesson flows, onboarding, profiles, parental controls, progress and local caching.

## Repository structure

```text
lib/
  core/          API, database, routing, audio and notifications
  features/      Authentication, lessons, profiles, progress and parent screens
  data/          Data access
  models/        Data models
  shared/        Reusable UI and utilities
assets/          Artwork, icons, sounds and fonts
test/            Automated tests
docs/            Technical notes
archive/         Archived implementations
```

## Current scope

Miftah's original target audience is children aged 6–9. Automated Quran recitation and pronunciation assessment are currently disabled; audio listening remains part of the learning experience. The archived implementation and details are documented in [the recitation note](docs/recitation-disabled.md).
