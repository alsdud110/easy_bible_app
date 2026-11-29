import 'dart:convert';
import 'dart:io';

import 'package:easy_bible_app/models/bible_data.dart';
import 'package:easy_bible_app/models/book_intro.dart';
import 'package:easy_bible_app/screens/bible/book_intro_screen.dart';
import 'package:easy_bible_app/theme/app_theme.dart';
import 'package:easy_bible_app/utils/keep_words.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('소개 글: 책 이름·장 범위·핵심 구절이 실제 성경과 맞다', () async {
    final raw = jsonDecode(File('assets/book_intro_ko.json').readAsStringSync())
        as Map<String, dynamic>;
    final bible = (jsonDecode(File('assets/bible.json').readAsStringSync())
            as Map<String, dynamic>)
        .cast<String, String>();
    expect(raw, isNotEmpty);
    for (final name in raw.keys) {
      final book = bibleBooks.firstWhere((b) => b.fullName == name);
      final intro = (await BookIntro.of(name))!;
      for (final o in intro.outline) {
        expect(o.from, inInclusiveRange(1, o.to), reason: '$name ${o.title}');
        expect(o.to, lessThanOrEqualTo(book.chapters), reason: name);
      }
      expect(intro.outline.first.from, 1, reason: name);
      expect(intro.outline.last.to, book.chapters, reason: name);
      for (final v in intro.keyVerses) {
        for (var n = v.verse; n <= (v.toVerse ?? v.verse); n++) {
          expect(
            bible['${book.name}${v.chapter}:$n'],
            isNotNull,
            reason: '$name ${v.chapter}:$n',
          );
        }
      }
      // 절 범위: 실제로 있는 절이고, 앞 구간 끝 바로 다음에서 시작한다.
      final o = intro.outline;
      for (var i = 0; i < o.length; i++) {
        final s = o[i];
        if (s.fromVerse == null) continue;
        expect(bible['${book.name}${s.from}:${s.fromVerse}'], isNotNull,
            reason: '$name ${s.from}:${s.fromVerse}');
        expect(bible['${book.name}${s.to}:${s.toVerse}'], isNotNull,
            reason: '$name ${s.to}:${s.toVerse}');
        final next = i + 1 < o.length ? o[i + 1] : null;
        final endsChapter =
            bible['${book.name}${s.to}:${s.toVerse! + 1}'] == null;
        if (next?.fromVerse != null && next!.from == s.to) {
          expect(next.fromVerse, s.toVerse! + 1, reason: '$name ${s.title}');
        } else {
          expect(endsChapter, isTrue, reason: '$name ${s.title} 장 끝');
        }
      }
    }
    expect(raw.keys, [for (final b in bibleBooks) b.fullName]);
  });

  test('영어(KJV) 소개: 66권, 숫자는 한국어와 같고 핵심 구절이 KJV에 있다', () async {
    final kjv = (jsonDecode(File('assets/bible_kjv.json').readAsStringSync())
            as Map<String, dynamic>)
        .cast<String, String>();
    for (final book in bibleBooks) {
      final ko = (await BookIntro.of(book.fullName))!;
      final en = (await BookIntro.of(book.fullName, english: true))!;
      expect(en.keyVerses, ko.keyVerses, reason: book.fullName);
      expect(
        [for (final o in en.outline) (o.from, o.fromVerse, o.to, o.toVerse)],
        [for (final o in ko.outline) (o.from, o.fromVerse, o.to, o.toVerse)],
        reason: book.fullName,
      );
      expect(en.summary, isNot(matches(RegExp('[가-힣]'))));
      for (final v in en.keyVerses) {
        for (var n = v.verse; n <= (v.toVerse ?? v.verse); n++) {
          expect(kjv['${book.getLocalizedName(false)}${v.chapter}:$n'],
              isNotNull,
              reason: '${book.eng} ${v.chapter}:$n');
        }
      }
    }
  });

  testWidgets('구성·핵심 구절·1장부터 읽기를 누르면 그곳으로 간다', (tester) async {
    final book = bibleBooks.firstWhere((b) => b.fullName == '창세기');
    final intro = (await tester.runAsync(() => BookIntro.of('창세기')))!;
    // 한 화면에 다 보이도록 길게
    tester.view.physicalSize = const Size(1170, 7500);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      home: BookIntroScreen(
        book: book,
        intro: intro,
        onOpenChapter: (c) => opened.add('$c'),
        onOpenVerse: (c, v) => opened.add('$c:$v'),
      ),
    ));
    await tester.pump();
    expect(find.text(keepWords('모세 (전통적 견해)')), findsOneWidget);

    await tester.tap(find.text('요셉'));
    await tester.tap(find.text('창세기 12:2'));
    await tester.tap(find.text('1장부터 읽기'));
    expect(opened, ['37', '12:2', '1']);
    expect(tester.takeException(), isNull);
  });
}
