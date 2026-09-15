import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:miftah/core/clock.dart';
import 'package:miftah/features/parent/data/parent_pin_repository.dart';
import 'package:miftah/features/parent/data/reminder_scheduler.dart';
import 'package:miftah/features/parent/domain/models/parent_dashboard.dart';
import 'package:miftah/features/parent/presentation/about_app_screen.dart';
import 'package:miftah/features/parent/presentation/open_parent_cabinet.dart';
import 'package:miftah/features/parent/presentation/parent_dashboard_screen.dart';
import 'package:miftah/features/parent/presentation/parent_security_screen.dart';
import 'package:miftah/features/parent/presentation/providers/parent_dashboard.dart'
    as parent_providers;
import 'package:miftah/features/parent/presentation/providers/parent_services.dart';
import 'package:miftah/features/parent/presentation/time_limit_screen.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:package_info_plus/package_info_plus.dart';

ParentDashboard sampleParentDashboard({
  int todayUsedSeconds = 120,
  int? dailyLimitMinutes = 30,
  List<DashboardChild>? children,
}) {
  return ParentDashboard(
    parent: ParentSummary(
      id: 1,
      subscriptionStatus: 'free',
      name: 'Амина',
      email: 'amina@test.dev',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
    settings: const ParentSettings(
      remindersEnabled: true,
      reminderTime: '19:00',
      timezone: 'UTC',
    ),
    children:
        children ??
        [
          DashboardChild(
            child: Child(
              id: 'child-1',
              parentId: 1,
              name: 'Ахмад',
              age: 7,
              avatarId: 'boy_1',
              currentStreak: 2,
              createdAt: DateTime.utc(2026, 1, 1),
              updatedAt: DateTime.utc(2026, 1, 1),
            ),
            dailyLimitMinutes: dailyLimitMinutes,
            moduleProgress: const [
              ModuleProgress(
                moduleId: 'alphabet',
                title: 'Алфавит',
                completedLessons: 2,
                totalLessons: 10,
                progressPercent: 20,
              ),
              ModuleProgress(
                moduleId: 'surahs',
                title: 'Суры',
                completedLessons: 1,
                totalLessons: 5,
                progressPercent: 20,
              ),
            ],
            todayUsedSeconds: todayUsedSeconds,
          ),
        ],
  );
}

DashboardChild sampleDashboardChild({
  required String id,
  required String name,
  int todayUsedSeconds = 0,
  DateTime? lastActivityDate,
  int currentStreak = 0,
  int? dailyLimitMinutes = 30,
  List<TodayCompletedLesson> todayCompletedLessons = const [],
}) {
  return DashboardChild(
    child: Child(
      id: id,
      parentId: 1,
      name: name,
      age: 7,
      avatarId: 'boy_1',
      currentStreak: currentStreak,
      lastActivityDate: lastActivityDate,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
    dailyLimitMinutes: dailyLimitMinutes,
    moduleProgress: const [
      ModuleProgress(
        moduleId: 'alphabet',
        title: 'Алфавит',
        completedLessons: 1,
        totalLessons: 10,
        progressPercent: 10,
      ),
    ],
    todayUsedSeconds: todayUsedSeconds,
    todayCompletedLessons: todayCompletedLessons,
  );
}

class FakeParentDashboardNotifier extends parent_providers.ParentDashboard {
  FakeParentDashboardNotifier(this.data);

  final ParentDashboard data;

  @override
  Future<ParentDashboard> build() async => data;
}

class FakeParentSettingsNotifier extends parent_providers.ParentSettings {
  FakeParentSettingsNotifier(this.data);

  final ParentSettings data;

  @override
  Future<ParentSettings> build() async => data;
}

List<Override> parentOverrides({
  ParentDashboard? dashboard,
  FakeReminderScheduler? scheduler,
}) {
  final data = dashboard ?? sampleParentDashboard();
  return [
    parent_providers.parentDashboardProvider.overrideWith(
      () => FakeParentDashboardNotifier(data),
    ),
    parent_providers.parentSettingsProvider.overrideWith(
      () => FakeParentSettingsNotifier(data.settings),
    ),
    reminderSchedulerProvider.overrideWithValue(
      scheduler ?? FakeReminderScheduler(),
    ),
    reminderSyncProvider.overrideWith((ref) {}),
    appClockProvider.overrideWithValue(FakeClock(DateTime(2026, 8, 12, 10))),
    childrenListProvider.overrideWith(
      () => _FakeChildrenList([for (final child in data.children) child.child]),
    ),
    appPackageInfoProvider.overrideWith(
      (ref) async => PackageInfo(
        appName: 'Miftah',
        packageName: 'com.miftah.miftah',
        version: '1.0.0',
        buildNumber: '1',
      ),
    ),
  ];
}

void main() {
  testWidgets('ParentDashboardScreen показывает семью и рабочие пункты', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(),
        child: const MaterialApp(home: ParentDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Кабинет родителя'), findsOneWidget);
    expect(find.text('Амина'), findsOneWidget);
    expect(find.text('amina@test.dev'), findsOneWidget);
    expect(find.text('Ахмад'), findsWidgets);
    expect(find.text('Сегодняшний успех'), findsOneWidget);
    expect(find.text('Можно похвалить вслух / обнять'), findsOneWidget);
    expect(
      find.text('Сегодня занимался · 2 мин · серия 2 дня'),
      findsOneWidget,
    );
    expect(find.text('Глава сегодня'), findsOneWidget);
    expect(find.text('Семейная цель'), findsNothing);
    expect(find.text('Алфавит 20%'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Управление профилями'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Управление профилями'), findsOneWidget);
    expect(find.text('Контроль времени'), findsOneWidget);
    expect(find.text('Уведомления'), findsOneWidget);
    expect(find.text('Безопасность и PIN'), findsOneWidget);
    expect(find.text('О приложении'), findsOneWidget);
    expect(find.text('Оформить подписку'), findsNothing);
    expect(find.textContaining('скоро появится'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Выйти из аккаунта'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Выйти из аккаунта'), findsOneWidget);
  });

  testWidgets('кнопка выхода полностью видна над системной панелью Xiaomi', (
    tester,
  ) async {
    const view = Size(360, 640);
    tester.view.physicalSize = view;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(),
        child: const MaterialApp(home: ParentDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Выйти из аккаунта'),
      60,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final logoutBox = tester.getRect(find.text('Выйти из аккаунта'));
    expect(logoutBox.bottom, lessThanOrEqualTo(640 - 48));
    expect(logoutBox.top, greaterThanOrEqualTo(0));
  });

  testWidgets('ParentDashboardScreen показывает ошибку и повтор', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...parentOverrides(),
          parent_providers.parentDashboardProvider.overrideWith(
            () => _ErrorParentDashboard(),
          ),
        ],
        child: const MaterialApp(home: ParentDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Не удалось загрузить кабинет'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);
  });

  testWidgets('TimeLimitScreen показывает варианты лимита', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(),
        child: const MaterialApp(home: TimeLimitScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Контроль времени'), findsOneWidget);
    expect(find.text('Ахмад'), findsOneWidget);
    expect(find.text('Без лимита'), findsOneWidget);
    expect(find.text('15 мин/день'), findsOneWidget);
    expect(find.text('30 мин/день'), findsWidgets);
  });

  testWidgets('AboutAppScreen показывает язык и версию', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(),
        child: const MaterialApp(home: AboutAppScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('О приложении'), findsOneWidget);
    expect(find.text('Язык приложения'), findsOneWidget);
    expect(find.text('Русский'), findsOneWidget);
    expect(find.text('1.0.0 (1)'), findsOneWidget);
  });

  testWidgets('ParentSecurityScreen открывает смену PIN', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(),
        child: const MaterialApp(home: ParentSecurityScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Безопасность и PIN'), findsOneWidget);
    await tester.tap(find.text('Сменить PIN-код'));
    await tester.pumpAndSettle();
    expect(find.text('Текущий PIN-код'), findsOneWidget);
  });

  testWidgets('подтверждение выхода показывает диалог', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(),
        child: const MaterialApp(home: ParentDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Выйти из аккаунта'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти из аккаунта'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти из аккаунта?'), findsOneWidget);
    expect(find.text('Отмена'), findsOneWidget);
  });

  testWidgets('сегодняшний успех показывает названия уроков за день', (
    tester,
  ) async {
    final dashboard = sampleParentDashboard(
      children: [
        sampleDashboardChild(
          id: 'child-1',
          name: 'Ахмад',
          todayUsedSeconds: 90,
          currentStreak: 1,
          todayCompletedLessons: const [
            TodayCompletedLesson(
              title: 'Дуа перед едой',
              moduleId: 'duas',
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(dashboard: dashboard),
        child: const MaterialApp(home: ParentDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Сегодня: Дуа перед едой · 1 мин · серия 1 день'), findsOneWidget);
    expect(find.text('Дуа перед едой'), findsWidgets);
  });

  testWidgets('семейная цель incomplete при двух детях', (tester) async {
    final dashboard = sampleParentDashboard(
      children: [
        sampleDashboardChild(
          id: 'child-1',
          name: 'Ахмад',
          todayUsedSeconds: 90,
          currentStreak: 1,
        ),
        sampleDashboardChild(id: 'child-2', name: 'Юсуф'),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(dashboard: dashboard),
        child: const MaterialApp(home: ParentDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Семейная цель'), findsOneWidget);
    expect(find.text('Глава сегодня'), findsNothing);
    expect(find.text('1 из 2'), findsOneWidget);
    expect(find.text('Все дети сегодня заходили учиться'), findsOneWidget);
    expect(find.text('Ахмад'), findsWidgets);
    expect(find.text('Юсуф'), findsWidgets);
    expect(find.textContaining('обогнал'), findsNothing);
  });

  testWidgets('семейная цель complete когда оба учились', (tester) async {
    final dashboard = sampleParentDashboard(
      children: [
        sampleDashboardChild(
          id: 'child-1',
          name: 'Ахмад',
          todayUsedSeconds: 60,
        ),
        sampleDashboardChild(
          id: 'child-2',
          name: 'Юсуф',
          lastActivityDate: DateTime(2026, 8, 12, 9),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: parentOverrides(dashboard: dashboard),
        child: const MaterialApp(home: ParentDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Семейная цель'), findsOneWidget);
    expect(find.text('Готово'), findsOneWidget);
    expect(
      find.text('Все сегодня заходили учиться. МашаАллах.'),
      findsOneWidget,
    );
  });

  testWidgets('openParentCabinet пускает в кабинет после верного PIN', (
    tester,
  ) async {
    final pinRepo = _MemoryParentPinRepository()..seed('1234');
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const _OpenCabinetHome(),
        ),
        GoRoute(
          path: '/parent',
          builder: (context, state) => const Scaffold(
            body: Text('Кабинет открыт'),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          parentPinRepositoryProvider.overrideWithValue(pinRepo),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.tap(find.text('Открыть кабинет'));
    await tester.pumpAndSettle();
    expect(find.text('Введите PIN-код'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.pumpAndSettle();

    expect(find.text('Кабинет открыт'), findsOneWidget);
  });
}

class _OpenCabinetHome extends ConsumerWidget {
  const _OpenCabinetHome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ElevatedButton(
        onPressed: () => openParentCabinet(context, ref),
        child: const Text('Открыть кабинет'),
      ),
    );
  }
}

class _MemoryParentPinRepository extends ParentPinRepository {
  _MemoryParentPinRepository()
    : super(secureStorage: const FlutterSecureStorage());

  String? _pin;

  void seed(String pin) => _pin = pin;

  @override
  Future<void> savePin(String pin) async => _pin = pin;

  @override
  Future<String?> getPin() async => _pin;

  @override
  Future<bool> verifyPin(String pin) async => _pin != null && _pin == pin;

  @override
  Future<void> clearPin() async => _pin = null;
}

class _ErrorParentDashboard extends parent_providers.ParentDashboard {
  @override
  Future<ParentDashboard> build() async {
    throw Exception('network');
  }
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
