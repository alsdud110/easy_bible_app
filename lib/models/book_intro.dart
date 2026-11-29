import 'dart:convert';

import 'package:flutter/services.dart';

/// 성경 각 권 소개 (assets/book_intro_ko.json). 글이 있는 권만 들어 있다.
class BookIntro {
  final String category;
  final String summary;
  final String author;
  final String date;
  final String place;
  final String audience;
  final List<({String title, String body})> themes;

  /// toVerse가 있으면 같은 장 verse~toVerse 범위
  final List<({int chapter, int verse, int? toVerse})> keyVerses;

  /// fromVerse·toVerse가 있으면 절 단위 범위(예: 12:1–25:18)
  final List<
      ({
        int from,
        int? fromVerse,
        int to,
        int? toVerse,
        String title,
        String body
      })> outline;

  BookIntro.fromJson(Map<String, dynamic> j)
      : category = j['category'],
        summary = j['summary'],
        author = j['author'],
        date = j['date'],
        place = j['place'],
        audience = j['audience'],
        themes = [
          for (final t in j['themes']) (title: t['title'], body: t['body'])
        ],
        keyVerses = [
          for (final v in j['keyVerses'])
            (chapter: v['chapter'], verse: v['verse'], toVerse: v['toVerse'])
        ],
        outline = [
          for (final o in j['outline'])
            (
              from: o['from'],
              fromVerse: o['fromVerse'],
              to: o['to'],
              toVerse: o['toVerse'],
              title: o['title'],
              body: o['body'],
            )
        ];

  static final _cache = <bool, Future<Map<String, BookIntro>>>{};

  /// 책 전체 이름(예: 창세기)으로 찾는다. [english]면 KJV 모드용 영어 소개.
  static Future<BookIntro?> of(String fullName, {bool english = false}) async =>
      (await _cache.putIfAbsent(english, () async {
        final raw = await rootBundle.loadString(
          english ? 'assets/book_intro_en.json' : 'assets/book_intro_ko.json',
        );
        return {
          for (final e in (jsonDecode(raw) as Map<String, dynamic>).entries)
            e.key: BookIntro.fromJson(e.value),
        };
      }))[fullName];
}
