import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../models/entities.dart';
import '../../state/app_controller.dart';
import 'lesson_screen.dart';

void showFailure(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        error is AppFailure ? error.message : 'Пожалуйста, попробуйте ещё раз.',
      ),
    ),
  );
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int index = 0;
  final pages = const [
    (
      'Добро пожаловать в Miftah',
      'Здесь можно спокойно знакомиться с основами ислама — в своём темпе.',
    ),
    (
      'Учимся бережно',
      'Нет рекламы, обратных отсчётов и наказаний. Ошибки помогают учиться.',
    ),
    (
      'Для родителей',
      'Данные ребёнка защищены, а управление профилями доступно только взрослому.',
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final item = pages[index];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                [
                  Icons.auto_stories,
                  Icons.favorite_outline,
                  Icons.lock_outline,
                ][index],
                size: 82,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 32),
              Text(
                item.$1,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(item.$2, textAlign: TextAlign.center),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () async {
                  if (index < pages.length - 1) {
                    setState(() => index++);
                  } else {
                    await context.read<AppController>().finishOnboarding();
                  }
                },
                child: Text(index == pages.length - 1 ? 'Продолжить' : 'Далее'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  final pin = TextEditingController();
  bool registration = false;
  bool loading = false;
  @override
  void dispose() {
    for (final c in [name, email, password, confirmation, pin]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(form.currentState?.validate() ?? false)) return;
    setState(() => loading = true);
    try {
      final app = context.read<AppController>();
      if (registration) {
        await app.register(
          name: name.text.trim(),
          email: email.text.trim(),
          password: password.text,
          confirmation: confirmation.text,
          parentPin: pin.text,
        );
      } else {
        await app.login(email: email.text.trim(), password: password.text);
      }
    } catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Miftah')),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    registration
                        ? 'Создать аккаунт родителя'
                        : 'Вход для родителя',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 20),
                  if (registration) _field(name, 'Ваше имя'),
                  _field(email, 'Электронная почта'),
                  _field(
                    password,
                    'Пароль (не менее 8 символов)',
                    obscure: true,
                  ),
                  if (registration) ...[
                    _field(confirmation, 'Повторите пароль', obscure: true),
                    _field(pin, 'Создайте PIN', number: true, max: 4),
                  ],
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: loading ? null : _submit,
                    child: Text(
                      loading
                          ? 'Подождите…'
                          : registration
                          ? 'Зарегистрироваться'
                          : 'Войти',
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => registration = !registration),
                    child: Text(
                      registration
                          ? 'У меня уже есть аккаунт'
                          : 'Создать новый аккаунт',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget _field(
    TextEditingController controller,
    String label, {
    bool obscure = false,
    bool number = false,
    int? max,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: number ? TextInputType.number : null,
      maxLength: max,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (v) {
        if ((v ?? '').trim().isEmpty) return 'Заполните это поле';
        if (label.startsWith('Пароль') && (v?.length ?? 0) < 8)
          return 'Не менее 8 символов';
        if (label.startsWith('Повторите') && v != password.text)
          return 'Пароли не совпадают';
        if (label.startsWith('Создайте') &&
            !RegExp(r'^\d{4}$').hasMatch(v ?? ''))
          return 'Введите 4 цифры';
        return null;
      },
    ),
  );
}

class ChildSelectionScreen extends StatelessWidget {
  const ChildSelectionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Кто сегодня учится?')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: app.children.isEmpty
                  ? const Center(
                      child: Text(
                        'Добавьте детский профиль, чтобы начать обучение.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView(
                      children: app.children
                          .map(
                            (c) => Card(
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.face_retouching_off),
                                ),
                                title: Text(c.name),
                                subtitle: Text(
                                  '${c.age} лет · уровень ${c.level}',
                                ),
                                onTap: () => app.setActiveChild(c),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
            FilledButton.icon(
              onPressed: app.children.length >= 4
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChildEditorScreen(),
                      ),
                    ),
              icon: const Icon(Icons.add),
              label: const Text('Добавить профиль'),
            ),
          ],
        ),
      ),
    );
  }
}

class ChildEditorScreen extends StatefulWidget {
  const ChildEditorScreen({super.key, this.child});
  final Child? child;
  @override
  State<ChildEditorScreen> createState() => _ChildEditorScreenState();
}

class _ChildEditorScreenState extends State<ChildEditorScreen> {
  late final name = TextEditingController(text: widget.child?.name);
  late final age = TextEditingController(
    text: widget.child?.age.toString() ?? '7',
  );
  final pin = TextEditingController();
  String avatar = 'boy_1';
  bool loading = false;
  @override
  void dispose() {
    name.dispose();
    age.dispose();
    pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.child == null ? 'Новый профиль' : 'Изменить профиль'),
    ),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(
              labelText: 'Имя ребёнка',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: age,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Возраст (от 3 до 13)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: avatar,
            decoration: const InputDecoration(
              labelText: 'Аватар',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 'boy_1', child: Text('Аватар 1')),
              DropdownMenuItem(value: 'boy_2', child: Text('Аватар 2')),
            ],
            onChanged: (v) => setState(() => avatar = v!),
          ),
          if (widget.child == null)
            TextField(
              controller: pin,
              maxLength: 4,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'PIN профиля (необязательно)',
                border: OutlineInputBorder(),
              ),
            ),
          const Spacer(),
          FilledButton(
            onPressed: loading ? null : _save,
            child: const Text('Сохранить'),
          ),
        ],
      ),
    ),
  );
  Future<void> _save() async {
    final value = int.tryParse(age.text);
    if (name.text.trim().isEmpty || value == null || value < 3 || value > 13) {
      showFailure(
        context,
        const AppFailure('Проверьте имя и возраст ребёнка.'),
      );
      return;
    }
    setState(() => loading = true);
    try {
      await context.read<AppController>().saveChild(
        existing: widget.child,
        name: name.text.trim(),
        age: value,
        avatarId: avatar,
        pinCode: pin.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      const ModulesPage(),
      const AchievementsPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(['Обучение', 'Достижения', 'Профиль'][tab])),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Учусь',
          ),
          NavigationDestination(
            icon: Icon(Icons.stars_outlined),
            label: 'Награды',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final child = app.activeChild!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Ас-саляму алейкум, ${child.name}!',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text('Уровень ${child.level} · ${child.totalPoints} очков'),
        const SizedBox(height: 16),
        if (app.modules.isEmpty)
          const Text(
            'Уроки временно недоступны. Попробуйте подключиться к интернету.',
          )
        else
          ...app.modules.map(
            (m) => Card(
              child: ExpansionTile(
                title: Text(m.title),
                children: m.lessons.where((l) => l.isApproved).map((l) {
                  final done = app.progressByLesson[l.id]?.completed == true;
                  final unlocked = isLessonUnlocked(
                    l,
                    m.lessons,
                    app.progressByLesson,
                  );
                  return ListTile(
                    enabled: unlocked,
                    leading: Icon(
                      done
                          ? Icons.check_circle
                          : unlocked
                          ? Icons.play_circle_outline
                          : Icons.lock_outline,
                    ),
                    title: Text(l.title),
                    onTap: unlocked
                        ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LessonScreen(summary: l),
                            ),
                          )
                        : null,
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }
}

class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Ваши достижения', style: Theme.of(context).textTheme.titleLarge),
        if (app.badges.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text('Достижения появятся после завершения уроков.'),
          )
        else
          ...app.badges.map(
            (b) => Card(
              child: ListTile(
                leading: Icon(
                  b.earned ? Icons.workspace_premium : Icons.lock_outline,
                ),
                title: Text(b.title),
                subtitle: Text(b.description),
              ),
            ),
          ),
      ],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          title: Text(app.activeChild!.name),
          subtitle: Text('${app.activeChild!.age} лет'),
          trailing: IconButton(
            icon: const Icon(Icons.switch_account),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChildSelectionScreen()),
            ),
          ),
        ),
        SwitchListTile(
          value: app.soundEnabled,
          onChanged: app.setSoundEnabled,
          title: const Text('Звук'),
        ),
        if (app.soundEnabled)
          ListTile(
            title: const Text('Громкость'),
            subtitle: Slider(value: app.volume, onChanged: app.setVolume),
          ),
        SwitchListTile(
          value: app.storyControlsVisible,
          onChanged: app.setStoryControlsVisible,
          title: const Text('Управление озвучкой историй'),
        ),
        ListTile(
          leading: const Icon(Icons.admin_panel_settings_outlined),
          title: const Text('Родительский раздел'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ParentPinScreen()),
          ),
        ),
      ],
    );
  }
}

class ParentPinScreen extends StatefulWidget {
  const ParentPinScreen({super.key});
  @override
  State<ParentPinScreen> createState() => _ParentPinScreenState();
}

class _ParentPinScreenState extends State<ParentPinScreen> {
  final pin = TextEditingController();
  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Родительский раздел')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text('Введите PIN родительского раздела.'),
          TextField(
            controller: pin,
            maxLength: 4,
            obscureText: true,
            keyboardType: TextInputType.number,
          ),
          FilledButton(
            onPressed: () async {
              if (await context.read<AppController>().verifyParentPin(
                pin.text,
              )) {
                if (mounted)
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ParentScreen()),
                  );
              } else if (mounted)
                showFailure(context, const AppFailure('PIN не совпадает.'));
            },
            child: const Text('Продолжить'),
          ),
        ],
      ),
    ),
  );
}

class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Родительский раздел')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Подписка'),
            subtitle: Text(app.parent?.subscriptionStatus ?? 'Неизвестно'),
          ),
          ...app.children.map(
            (c) => Card(
              child: ListTile(
                title: Text(c.name),
                subtitle: Text('Очки: ${c.totalPoints}'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChildEditorScreen(child: c),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Выйти из аккаунта'),
            onTap: app.logout,
          ),
        ],
      ),
    );
  }
}
