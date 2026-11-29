import 'package:easy_bible_app/services/reading_progress_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('마지막 위치와 읽은 장을 저장·조회한다', () async {
    SharedPreferences.setMockInitialValues({'last_read': '깨진값'});
    expect(await ReadingProgress.last(), isNull);

    await ReadingProgress.saveLast(42, 3, 16);
    expect(await ReadingProgress.last(), (book: 42, chapter: 3, verse: 16));

    await ReadingProgress.markRead(42, 3);
    await ReadingProgress.markRead(42, 3);
    await ReadingProgress.markRead(42, 5);
    await ReadingProgress.markRead(4, 2); // 다른 책, 접두사 4: 와 42: 를 헷갈리면 안 됨
    expect(await ReadingProgress.readChapters(42), {3, 5});
    expect(await ReadingProgress.readChapters(4), {2});
  });
}
