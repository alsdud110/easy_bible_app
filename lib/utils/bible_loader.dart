import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'bible_key_converter.dart';
import '../providers/language_provider.dart';

/// 언어별 성경 JSON 로드 및 관리
class BibleLoader {
  static final Map<BibleLanguage, Map<String, String>> _cache = {};

  /// 한글 성경 로드 (개역개정)
  static Future<Map<String, String>> loadKoreanBible() =>
      loadBible(BibleLanguage.korean);

  /// 표준새번역개정판 성경 로드
  static Future<Map<String, String>> loadSnbBible() =>
      loadBible(BibleLanguage.snb);

  /// 영어 성경 로드
  static Future<Map<String, String>> loadEnglishBible() =>
      loadBible(BibleLanguage.english);

  /// 언어에 따라 적절한 성경 로드
  static Future<Map<String, String>> loadBible(BibleLanguage language) async {
    final cached = _cache[language];
    if (cached != null) return cached;

    final jsonString = await rootBundle.loadString(language.assetPath);
    final Map<String, dynamic> raw = json.decode(jsonString);
    return _cache[language] = raw.map((k, v) => MapEntry(k, v as String));
  }

  /// 캐시 초기화 (메모리 절약이 필요할 경우)
  static void clearCache() => _cache.clear();
}

/// 특정 책의 특정 장에 대한 구절 추출
class BibleVerseExtractor {
  /// 한글 성경에서 구절 추출
  /// 예: extractVerses('창', 1) → {1: "태초에...", 2: "땅이..."}
  static Future<Map<int, String>> extractKoreanVerses(
    String bookName,
    int chapter,
  ) async {
    final bible = await BibleLoader.loadKoreanBible();
    return _extractVerses(bible, bookName, chapter);
  }

  /// 표준새번역개정판에서 구절 추출
  static Future<Map<int, String>> extractSnbVerses(
    String bookName,
    int chapter,
  ) async {
    final bible = await BibleLoader.loadSnbBible();
    return _extractVerses(bible, bookName, chapter);
  }

  /// 영어 성경에서 구절 추출
  /// 예: extractVerses('Gen', 1) → {1: "In the beginning...", 2: "And the earth..."}
  static Future<Map<int, String>> extractEnglishVerses(
    String bookName,
    int chapter,
  ) async {
    final bible = await BibleLoader.loadEnglishBible();
    return _extractVerses(bible, bookName, chapter);
  }

  /// 언어에 따라 구절 추출
  static Future<Map<int, String>> extractVerses(
    BibleLanguage language,
    String bookName,
    int chapter,
  ) async {
    // 영어 번역본은 한글 책 이름이 들어올 수 있으므로 영어로 변환
    final name = language.isEnglish
        ? BookNameConverter.koreanToEnglish(bookName)
        : bookName;
    return _extractVerses(await BibleLoader.loadBible(language), name, chapter);
  }

  /// 내부 구현: 성경 맵에서 특정 책과 장의 구절들 추출
  static Map<int, String> _extractVerses(
    Map<String, String> bible,
    String bookName,
    int chapter,
  ) {
    final result = <int, String>{};
    final prefix = '$bookName$chapter:';

    for (var entry in bible.entries) {
      if (entry.key.startsWith(prefix)) {
        final verseNumStr = entry.key.substring(prefix.length);
        final verseNum = int.tryParse(verseNumStr);
        if (verseNum != null) {
          result[verseNum] = entry.value;
        }
      }
    }

    return result;
  }
}

/// 하위 호환성을 위한 기존 함수
@Deprecated('Use BibleLoader.loadKoreanBible() instead')
Future<Map<String, String>> loadBibleJson() async {
  return await BibleLoader.loadKoreanBible();
}
