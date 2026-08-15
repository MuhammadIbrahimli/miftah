import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/features/profiles/domain/child_edit_scope.dart';

void main() {
  group('ChildEditScope', () {
    test('identity и style поля не пересекаются', () {
      for (final field in ChildEditScope.identityFields) {
        expect(ChildEditScope.styleFields, isNot(contains(field)));
      }
      for (final field in ChildEditScope.styleFields) {
        expect(ChildEditScope.identityFields, isNot(contains(field)));
      }
    });

    test('avatar_id — общее поле, не входит в style-only набор', () {
      expect(ChildEditScope.sharedAvatarField, 'avatar_id');
      expect(ChildEditScope.identityFields, isNot(contains('avatar_id')));
      expect(ChildEditScope.styleFields, isNot(contains('avatar_id')));
    });
  });
}
