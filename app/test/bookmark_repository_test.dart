import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app/data/bookmark_repository.dart';

void main() {
  late BookmarkRepository repo;

  setUp(() {
    // Fresh in-memory storage for each test; nothing touches the device.
    SharedPreferences.setMockInitialValues({});
    repo = BookmarkRepository();
  });

  test('bookmarking a session saves its id', () async {
    final ids = await repo.load();
    expect(ids, isEmpty);

    await repo.save({...ids, 's02'});

    expect(await repo.load(), {'s02'});
  });

  test('removing a bookmark deletes only that id', () async {
    await repo.save({'s01', 's02'});

    final ids = await repo.load()..remove('s01');
    await repo.save(ids);

    expect(await repo.load(), {'s02'});
  });
}
