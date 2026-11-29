// 책 소개 캡처: flutter test tool/book_intro_shots_test.dart --update-goldens
// 결과는 tool/shots/book_intro/ 에 생긴다.
import 'package:easy_bible_app/models/bible_data.dart';
import 'package:easy_bible_app/models/book_intro.dart';
import 'package:easy_bible_app/providers/language_provider.dart';
import 'package:easy_bible_app/screens/bible/book_intro_screen.dart';
import 'package:easy_bible_app/screens/bible/chapter_selector.dart';
import 'package:easy_bible_app/theme/app_theme.dart';
import 'package:easy_bible_app/utils/bible_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'card_shots_test.dart' show loadFonts;

BibleData bookNamed(String name) =>
    bibleBooks.firstWhere((b) => b.fullName == name);

void main() {
  setUpAll(loadFonts);

  for (final (name, english) in [('창세기', true), ('시편', true), ('빌레몬서', true)]) {
    testWidgets('$name 영어', (tester) async {
      final book = bookNamed(name);
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      addTearDown(tester.view.reset);
      final intro = (await tester.runAsync(() async {
        await BibleLoader.loadEnglishBible();
        return BookIntro.of(name, english: english);
      }))!;
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: BookIntroScreen(
          book: book,
          intro: intro,
          english: true,
          onOpenChapter: (_) {},
          onOpenVerse: (_, __) {},
        ),
      ));
      await tester.pump();
      await tester.pump();
      var height = 844.0;
      for (var n = 0; n < 5; n++) {
        final extent = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .maxScrollExtent;
        if (extent < 1) break;
        height += extent;
        tester.view.physicalSize = Size(390 * 3, height * 3);
        await tester.pump();
      }
      await expectLater(
        find.byType(BookIntroScreen),
        matchesGoldenFile('shots/book_intro/en_${book.eng.toLowerCase()}.png'),
      );
    });
  }

  for (final (name, dark, height) in [
    ('창세기', false, 1800.0),
    ('창세기', true, 1800.0),
    ('시편', false, 1800.0),
    ('요한복음', false, 1800.0),
    ('로마서', false, 1800.0),
    ('누가복음', false, 1900.0),
    ('유다서', false, 1800.0),
  ]) {
    testWidgets('$name ${dark ? '다크' : '라이트'}', (tester) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = Size(390 * 3, height * 3);
      addTearDown(tester.view.reset);
      final intro = (await tester.runAsync(() async {
        await BibleLoader.loadKoreanBible();
        return BookIntro.of(name);
      }))!;
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? appThemeDark : appTheme,
        home: BookIntroScreen(
          book: bookNamed(name),
          intro: intro,
          onOpenChapter: (_) {},
          onOpenVerse: (_, __) {},
        ),
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(BookIntroScreen),
        matchesGoldenFile(
          'shots/book_intro/${bibleBooks.indexOf(bookNamed(name)) + 1}'
          '_${bookNamed(name).eng.toLowerCase()}${dark ? '_dark' : ''}.png',
        ),
      );
    });
  }

  testWidgets('장 선택 화면의 소개 바로가기', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    addTearDown(tester.view.reset);
    await tester.runAsync(() => BookIntro.of('창세기'));
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: ChapterSelector(
          book: bookNamed('창세기'),
          onSelect: (_) {},
          onBack: () {},
          bannerAdWidget: const SizedBox.shrink(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ChapterSelector),
      matchesGoldenFile('shots/book_intro/0_chapter_selector.png'),
    );
  });
}
