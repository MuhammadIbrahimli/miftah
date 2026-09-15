import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:miftah/core/network/api_client.dart';
import 'package:miftah/core/theme/app_theme.dart';
import 'package:miftah/features/auth/presentation/providers/auth_state.dart';
import 'package:miftah/features/onboarding/data/child_learning_preferences.dart';
import 'package:miftah/features/onboarding/data/onboarding_preferences.dart';
import 'package:miftah/features/onboarding/presentation/onboarding_screen.dart';
import 'package:miftah/features/profiles/data/children_repository.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/domain/models/profile_avatar.dart';
import 'package:miftah/features/profiles/presentation/providers/avatars_catalog.dart';

void main() {
  final sampleAvatars = [
    const ProfileAvatar(
      id: 'boy_1',
      label: 'Мальчик 1',
      gender: 'boy',
      path: 'avatars/boy_1.png',
    ),
    const ProfileAvatar(
      id: 'girl_1',
      label: 'Девочка 1',
      gender: 'girl',
      path: 'avatars/girl_1.png',
    ),
  ];

  testWidgets('onboarding-квиз проходит шаги и сохраняет флаг', (
    tester,
  ) async {
    final preferences = _FakeOnboardingPreferences();
    final repository = _FakeChildrenRepository();
    final router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (_, _) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/auth-choice',
          builder: (_, _) => const Scaffold(body: Text('Выбор входа')),
        ),
        GoRoute(
          path: '/child/:childId/learn',
          builder: (_, state) => Scaffold(
            body: Text('Модули ${state.pathParameters['childId']}'),
          ),
        ),
      ],
    );

    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingPreferencesProvider.overrideWithValue(preferences),
          childLearningPreferencesProvider.overrideWithValue(
            _FakeLearningPreferences(),
          ),
          authStateProvider.overrideWith(_LoggedInAuthState.new),
          childrenRepositoryProvider.overrideWithValue(repository),
          avatarsCatalogProvider.overrideWith(
            () => _FakeAvatarsCatalog(sampleAvatars),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    expect(
      find.text('Обучение Исламу, которое действительно нравится детям'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.text(
              'Обучение Исламу, которое действительно нравится детям',
            ),
          )
          .style
          ?.color,
      AppColors.textPrimary,
    );

    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();

    expect(find.text('Сколько лет вашему ребёнку?'), findsOneWidget);
    expect(find.text('7 лет'), findsOneWidget);
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();

    expect(
      find.text('Что хотите изучить в первую очередь?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Арабский алфавит'));
    await tester.pumpAndSettle();

    expect(find.text('Как зовут вашего ребёнка?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Ахмад');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Мальчик'));
    await tester.pumpAndSettle();

    expect(find.text('Выберите аватар'), findsOneWidget);

    await tester.tap(find.text('Создать персональный план'));
    // LoadingScreen: jump 4→6, create profile, minDuration 2с.
    await tester.pump(); // post-frame: skip + mount Loading
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('Книга для Ахмад готова!'), findsOneWidget);

    await tester.tap(find.text('Открыть первую главу'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(preferences.hasBeenMarked, isTrue);
    expect(find.text('Модули child-test-1'), findsOneWidget);
    expect(repository.lastCreatedName, 'Ахмад');
    expect(repository.lastCreatedAvatarId, 'boy_1');
  });
}

class _FakeOnboardingPreferences implements OnboardingPreferences {
  bool hasBeenMarked = false;

  @override
  Future<bool> hasSeenOnboarding() async => hasBeenMarked;

  @override
  Future<void> markOnboardingSeen() async {
    hasBeenMarked = true;
  }
}

class _FakeLearningPreferences implements ChildLearningPreferences {
  @override
  Future<void> savePreferredModule(String childId, String? moduleId) async {}

  @override
  Future<String?> readPreferredModule(String childId) async => null;

  @override
  Future<void> dismissAgeBanner(String childId) async {}

  @override
  Future<bool> isAgeBannerDismissed(String childId) async => false;

  @override
  Future<void> markParentShareCardShown(String childId, {DateTime? now}) async {}

  @override
  Future<bool> wasParentShareCardShownToday(
    String childId, {
    DateTime? now,
  }) async => false;
}

class _LoggedInAuthState extends AuthState {
  @override
  Future<bool> build() async => true;
}

class _FakeAvatarsCatalog extends AvatarsCatalog {
  _FakeAvatarsCatalog(this.avatars);

  final List<ProfileAvatar> avatars;

  @override
  Future<List<ProfileAvatar>> build() async => avatars;
}

class _FakeChildrenRepository extends ChildrenRepository {
  _FakeChildrenRepository() : super(apiClient: _UnusedApiClient());

  String? lastCreatedName;
  String? lastCreatedAvatarId;

  @override
  Future<List<Child>> getChildren() async => const [];

  @override
  Future<Child> createChild({
    required String name,
    required int age,
    String? avatarId,
    int? avatarColor,
  }) async {
    lastCreatedName = name;
    lastCreatedAvatarId = avatarId ?? avatarColor?.toString() ?? 'default';
    return Child(
      id: 'child-test-1',
      parentId: 1,
      name: name,
      age: age,
      avatarId: lastCreatedAvatarId!,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  }
}

class _UnusedApiClient extends ApiClient {
  _UnusedApiClient() : super(secureStorage: const FlutterSecureStorage());
}
