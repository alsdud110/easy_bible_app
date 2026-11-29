import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// 성경 탭의 마지막 읽은 곳과 끝까지 읽은 장. 책은 bibleBooks 인덱스.
class ReadingProgress {
  static const _lastKey = 'last_read';
  static const _readKey = 'read_chapters';

  static Future<void> saveLast(int book, int chapter, int verse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastKey, '$book:$chapter:$verse');
  }

  static Future<({int book, int chapter, int verse})?> last() async {
    final prefs = await SharedPreferences.getInstance();
    final p = prefs.getString(_lastKey)?.split(':').map(int.tryParse).toList();
    if (p == null || p.length != 3 || p.contains(null)) return null;
    return (book: p[0]!, chapter: p[1]!, verse: p[2]!);
  }

  static Future<void> markRead(int book, int chapter) async {
    final prefs = await SharedPreferences.getInstance();
    final read = prefs.getStringList(_readKey) ?? [];
    if (read.contains('$book:$chapter')) return;
    await prefs.setStringList(_readKey, [...read, '$book:$chapter']);
  }

  /// 해당 책에서 끝까지 읽은 장 번호들
  static Future<Set<int>> readChapters(int book) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final s in prefs.getStringList(_readKey) ?? <String>[])
        if (s.startsWith('$book:')) int.parse(s.substring('$book:'.length)),
    };
  }
}

/// 화면 항상 켜기 설정. 켜 두면 앱이 열려 있는 동안 화면이 꺼지지 않는다.
class KeepScreenOn {
  static const _key = 'keep_screen_on';
  static final enabled = ValueNotifier(false);

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    await set(prefs.getBool(_key) ?? false, save: false);
  }

  static Future<void> set(bool on, {bool save = true}) async {
    enabled.value = on;
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (e) {
      debugPrint('⚠️ 화면 켜짐 유지 실패: $e');
    }
    if (save) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, on);
    }
  }
}
