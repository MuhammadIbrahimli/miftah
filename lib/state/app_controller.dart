import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import '../data/api_client.dart';
import '../data/local_store.dart';
import '../models/entities.dart';

class AppController extends ChangeNotifier {
  AppController._({
    required this.preferences,
    required this.storage,
    required this.store,
  }) {
    api = ApiClient(tokenProvider: () => storage.read(key: _tokenKey));
  }

  static const _tokenKey = 'auth_token';
  static const _parentPinKey = 'parent_pin';
  static const _onboardingKey = 'onboarding_complete';
  static const _activeChildKey = 'active_child_id';
  static const _soundKey = 'sound_enabled';
  static const _volumeKey = 'sound_volume';
  static const _storyControlsKey = 'story_controls_visible';

  final SharedPreferences preferences;
  final FlutterSecureStorage storage;
  final LocalStore store;
  late final ApiClient api;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool initializing = true;
  bool online = true;
  bool onboardingComplete = false;
  bool soundEnabled = true;
  double volume = .7;
  bool storyControlsVisible = true;
  Parent? parent;
  List<Child> children = const [];
  Child? activeChild;
  List<LearningModule> modules = const [];
  Map<String, Progress> progressByLesson = {};
  List<Badge> badges = const [];
  List<Badge> newlyAwardedBadges = const [];

  bool get authenticated => parent != null;
  bool get readyForLearning => authenticated && activeChild != null;

  static Future<AppController> create() async {
    final controller = AppController._(
      preferences: await SharedPreferences.getInstance(),
      storage: const FlutterSecureStorage(),
      store: LocalStore(),
    );
    await controller.initialize();
    return controller;
  }

  Future<void> initialize() async {
    onboardingComplete = preferences.getBool(_onboardingKey) ?? false;
    soundEnabled = preferences.getBool(_soundKey) ?? true;
    volume = preferences.getDouble(_volumeKey) ?? .7;
    storyControlsVisible = preferences.getBool(_storyControlsKey) ?? true;
    children = await store.cachedChildren();
    modules = await store.cachedModules();
    final activeId = preferences.getString(_activeChildKey);
    activeChild = _childById(activeId);
    final connection = await Connectivity().checkConnectivity();
    online = connection.any((item) => item != ConnectivityResult.none);
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) async {
      final wasOffline = !online;
      online = results.any((item) => item != ConnectivityResult.none);
      notifyListeners();
      if (wasOffline && online && authenticated) await refreshFromNetwork();
    });
    if (await storage.read(key: _tokenKey) != null) {
      await refreshFromNetwork(silent: true);
    }
    if (activeChild != null)
      await loadProgress(activeChild!.id, preferCache: true);
    initializing = false;
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmation,
    required String parentPin,
  }) async {
    final result = await api.register(
      name: name,
      email: email,
      password: password,
      confirmation: confirmation,
    );
    await _saveSession(result);
    await setParentPin(parentPin);
  }

  Future<void> login({required String email, required String password}) async {
    final result = await api.login(email: email, password: password);
    await _saveSession(result);
  }

  Future<void> _saveSession(AuthResult result) async {
    await storage.write(key: _tokenKey, value: result.token);
    parent = result.parent;
    await refreshFromNetwork(silent: true);
    notifyListeners();
  }

  Future<void> refreshFromNetwork({bool silent = false}) async {
    if (!online) return;
    try {
      final loadedChildren = await api.children();
      children = loadedChildren;
      await store.cacheChildren(children);
      activeChild =
          _childById(preferences.getString(_activeChildKey)) ??
          (children.isNotEmpty ? children.first : null);
      if (activeChild != null)
        await preferences.setString(_activeChildKey, activeChild!.id);
      final loadedModules = await api.lessons();
      modules = loadedModules;
      await store.cacheModules(modules);
      if (activeChild != null) {
        await syncPending();
        await loadProgress(activeChild!.id);
        badges = await api.badges(activeChild!.id);
      }
    } on AppFailure catch (error) {
      if (error.statusCode == 401) await _clearSession(clearCache: false);
      if (!silent) rethrow;
    } catch (_) {
      if (!silent) rethrow;
    } finally {
      notifyListeners();
    }
  }

  Future<void> finishOnboarding() async {
    onboardingComplete = true;
    await preferences.setBool(_onboardingKey, true);
    notifyListeners();
  }

  Future<void> setParentPin(String pin) async {
    if (!RegExp(r'^\d{4}$').hasMatch(pin))
      throw const AppFailure('PIN должен состоять из четырёх цифр.');
    await storage.write(key: _parentPinKey, value: pin);
  }

  Future<bool> verifyParentPin(String pin) async =>
      (await storage.read(key: _parentPinKey)) == pin;

  Future<void> setActiveChild(Child child) async {
    activeChild = child;
    await preferences.setString(_activeChildKey, child.id);
    await loadProgress(child.id, preferCache: true);
    if (online) {
      try {
        badges = await api.badges(child.id);
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<Child> saveChild({
    Child? existing,
    required String name,
    required int age,
    required String avatarId,
    String? pinCode,
  }) async {
    if (existing == null && children.length >= 4)
      throw const AppFailure(
        'Можно создать не более четырёх детских профилей.',
      );
    final child = existing == null
        ? await api.createChild(
            name: name,
            age: age,
            avatarId: avatarId,
            pinCode: pinCode,
          )
        : await api.updateChild(
            Child(
              id: existing.id,
              parentId: existing.parentId,
              name: name,
              age: age,
              avatarId: avatarId,
              avatarUrl: existing.avatarUrl,
              hasPin: existing.hasPin,
              currentStreak: existing.currentStreak,
              longestStreak: existing.longestStreak,
              lastActivityDate: existing.lastActivityDate,
              totalPoints: existing.totalPoints,
              createdAt: existing.createdAt,
              updatedAt: existing.updatedAt,
            ),
          );
    children = existing == null
        ? [...children, child]
        : children.map((item) => item.id == child.id ? child : item).toList();
    await store.cacheChildren(children);
    await setActiveChild(child);
    return child;
  }

  Future<void> deleteChild(Child child) async {
    await api.deleteChild(child.id);
    children = children.where((item) => item.id != child.id).toList();
    if (activeChild?.id == child.id)
      activeChild = children.isEmpty ? null : children.first;
    if (activeChild != null)
      await preferences.setString(_activeChildKey, activeChild!.id);
    else
      await preferences.remove(_activeChildKey);
    await store.cacheChildren(children);
    notifyListeners();
  }

  Future<void> loadProgress(String childId, {bool preferCache = false}) async {
    if (preferCache || !online) {
      final cached = await store.cachedProgress(childId);
      if (cached.isNotEmpty)
        progressByLesson = {for (final item in cached) item.lessonId: item};
    }
    if (online) {
      try {
        final remote = await api.progress(childId);
        progressByLesson = {for (final item in remote) item.lessonId: item};
        await store.cacheProgress(childId, remote);
      } on AppFailure catch (error) {
        if (error.statusCode == 401) await _clearSession(clearCache: false);
      }
    }
    notifyListeners();
  }

  Future<Lesson?> lessonDetail(Lesson summary) async {
    final cached = await store.cachedLesson(summary.id);
    if (cached != null) return cached;
    if (!online) return null;
    try {
      final remote = await api.lesson(summary.id);
      await store.cacheLesson(remote);
      return remote;
    } catch (_) {
      return null;
    }
  }

  Future<void> completeLesson(String lessonId, int stars) async {
    final child = activeChild;
    if (child == null)
      throw const AppFailure('Сначала выберите детский профиль.');
    final optimistic = Progress(
      id: 'local-$lessonId',
      childId: child.id,
      lessonId: lessonId,
      completed: true,
      stars: stars.clamp(0, 3).toInt(),
      completedAt: DateTime.now(),
    );
    progressByLesson = {...progressByLesson, lessonId: optimistic};
    await store.cacheProgress(child.id, progressByLesson.values.toList());
    notifyListeners();
    if (!online) {
      await store.queueProgress(child.id, lessonId, stars);
      return;
    }
    try {
      final result = await api.saveProgress(child.id, lessonId, stars);
      progressByLesson = {...progressByLesson, lessonId: result.progress};
      newlyAwardedBadges = result.newBadges;
      await store.cacheProgress(child.id, progressByLesson.values.toList());
      await refreshFromNetwork(silent: true);
    } catch (_) {
      await store.queueProgress(child.id, lessonId, stars);
    }
    notifyListeners();
  }

  Future<void> syncPending() async {
    if (!online) return;
    for (final item in await store.pendingProgress()) {
      try {
        final result = await api.saveProgress(
          item.childId,
          item.lessonId,
          item.stars,
        );
        if (item.childId == activeChild?.id) {
          progressByLesson = {
            ...progressByLesson,
            item.lessonId: result.progress,
          };
          newlyAwardedBadges = [...newlyAwardedBadges, ...result.newBadges];
        }
        await store.removePending(item.childId, item.lessonId);
      } catch (_) {
        break;
      }
    }
    if (activeChild != null)
      await store.cacheProgress(
        activeChild!.id,
        progressByLesson.values.toList(),
      );
  }

  Future<void> setSoundEnabled(bool value) async {
    soundEnabled = value;
    await preferences.setBool(_soundKey, value);
    notifyListeners();
  }

  Future<void> setVolume(double value) async {
    volume = value.clamp(0, 1);
    await preferences.setDouble(_volumeKey, volume);
    notifyListeners();
  }

  Future<void> setStoryControlsVisible(bool value) async {
    storyControlsVisible = value;
    await preferences.setBool(_storyControlsKey, value);
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      if (online) await api.logout();
    } catch (_) {}
    await _clearSession(clearCache: true);
  }

  Future<void> _clearSession({required bool clearCache}) async {
    await storage.delete(key: _tokenKey);
    await storage.delete(key: _parentPinKey);
    parent = null;
    children = const [];
    activeChild = null;
    progressByLesson = {};
    badges = const [];
    newlyAwardedBadges = const [];
    await preferences.remove(_activeChildKey);
    if (clearCache) await store.clear();
    notifyListeners();
  }

  Child? _childById(String? id) {
    if (id != null) {
      for (final child in children) {
        if (child.id == id) return child;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    store.close();
    super.dispose();
  }
}
