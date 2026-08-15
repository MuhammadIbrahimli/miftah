import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miftah/core/database/app_database.dart';

void main() {
  test('generic SWR payload сохраняется и очищается при logout', () async {
    final database = AppDatabase.forExecutor(NativeDatabase.memory());
    addTearDown(database.close);

    await database.cachePayload('children', '[{"id":"child-1"}]');

    expect(await database.getCachedPayload('children'), '[{"id":"child-1"}]');

    await database.clearCachedPayloads();
    expect(await database.getCachedPayload('children'), isNull);
  });
}
