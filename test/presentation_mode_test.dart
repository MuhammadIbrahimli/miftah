import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/child_presentation_mode.dart';
import 'package:miftah/features/profiles/domain/models/child.dart';
import 'package:miftah/features/profiles/presentation/providers/children_list.dart';
import 'package:miftah/features/profiles/presentation/providers/presentation_mode.dart';
import 'package:miftah/shared/utils/arabic_script.dart';
import 'package:miftah/shared/utils/child_age.dart';

void main() {
  group('presentationModeFromAge', () {
    test('порог 8/9, в том числе вне 6–9', () {
      expect(presentationModeFromAge(3), ChildPresentationMode.junior);
      expect(presentationModeFromAge(4), ChildPresentationMode.junior);
      expect(presentationModeFromAge(7), ChildPresentationMode.junior);
      expect(presentationModeFromAge(8), ChildPresentationMode.junior);
      expect(presentationModeFromAge(9), ChildPresentationMode.older);
      expect(presentationModeFromAge(11), ChildPresentationMode.older);
      expect(presentationModeFromAge(12), ChildPresentationMode.older);
    });
  });

  group('isAgeContentAvailable', () {
    test('контент только для 6–9', () {
      expect(isAgeContentAvailable(4), isFalse);
      expect(isAgeContentAvailable(7), isTrue);
      expect(isAgeContentAvailable(9), isTrue);
      expect(isAgeContentAvailable(12), isFalse);
    });
  });

  group('arabic script', () {
    test('не считает русский безопасным TTS при арабских буквах', () {
      expect(containsArabicScript('Как называется буква ا?'), isTrue);
      expect(isSafeForRussianTts('Как называется буква ا?'), isFalse);
      expect(isSafeForRussianTts('Как называется первая буква?'), isTrue);
    });
  });

  test('presentationModeProvider читает возраст из Child', () async {
    final container = ProviderContainer(
      overrides: [
        childrenListProvider.overrideWith(
          () => _FakeChildrenList([
            _child(id: 'junior-7', age: 7),
            _child(id: 'older-11', age: 11),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(childrenListProvider.future);

    expect(
      container.read(presentationModeProvider('junior-7')),
      ChildPresentationMode.junior,
    );
    expect(
      container.read(presentationModeProvider('older-11')),
      ChildPresentationMode.older,
    );
    expect(
      container.read(presentationModeProvider('missing')),
      ChildPresentationMode.junior,
    );
  });
}

Child _child({required String id, required int age}) {
  return Child(
    id: id,
    parentId: 1,
    name: 'Тест',
    age: age,
    avatarId: 'boy_1',
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}

class _FakeChildrenList extends ChildrenList {
  _FakeChildrenList(this.children);

  final List<Child> children;

  @override
  Future<List<Child>> build() async => children;
}
