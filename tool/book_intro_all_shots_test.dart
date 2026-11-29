// 66권 소개 전체 캡처: flutter test tool/book_intro_all_shots_test.dart --update-goldens
// 권마다 tool/shots/book_intro_all/, 11권씩 모은 한 장은 sheet_*.png
import 'package:easy_bible_app/models/bible_data.dart';
import 'package:easy_bible_app/models/book_intro.dart';
import 'package:easy_bible_app/screens/bible/book_intro_screen.dart';
import 'package:easy_bible_app/theme/app_theme.dart';
import 'package:easy_bible_app/utils/bible_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'card_shots_test.dart' show loadFonts;

const width = 390.0;

Widget screen(BibleData book, BookIntro intro) => BookIntroScreen(
      book: book,
      intro: intro,
      onOpenChapter: (_) {},
      onOpenVerse: (_, __) {},
    );

Widget app(Widget home) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: home,
    );

void main() {
  setUpAll(loadFonts);
  final heights = <String, double>{};

  Future<BookIntro> prepare(WidgetTester tester, BibleData book) async =>
      (await tester.runAsync(() async {
        await BibleLoader.loadKoreanBible();
        return BookIntro.of(book.fullName);
      }))!;

  for (final (i, book) in bibleBooks.indexed) {
    testWidgets('${i + 1} ${book.fullName}', (tester) async {
      final intro = await prepare(tester, book);
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(width * 2, 844 * 2);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(screen(book, intro)));
      await tester.pump();
      await tester.pump();
      // 스크롤 없이 다 보이도록, 남은 스크롤이 없어질 때까지 늘린다.
      var height = 844.0;
      for (var n = 0; n < 5; n++) {
        final extent = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .maxScrollExtent;
        if (extent < 1) break;
        height += extent;
        tester.view.physicalSize = Size(width * 2, height * 2);
        await tester.pump();
      }
      heights[book.fullName] = height;
      await expectLater(
        find.byType(BookIntroScreen),
        matchesGoldenFile(
          'shots/book_intro_all/${(i + 1).toString().padLeft(2, '0')}_${book.fullName}.png',
        ),
      );
    });
  }

  for (var s = 0; s < 6; s++) {
    testWidgets('모아보기 ${s + 1}', (tester) async {
      final books = bibleBooks.skip(s * 11).take(11).toList();
      final intros = [for (final b in books) await prepare(tester, b)];
      final h = books.map((b) => heights[b.fullName]!).reduce(
            (a, b) => a > b ? a : b,
          );
      const gap = 24.0;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize =
          Size(books.length * (width + gap) + gap, h + gap * 2);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          color: const Color(0xFFDDDAD4),
          padding: const EdgeInsets.all(gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, b) in books.indexed) ...[
                if (i > 0) const SizedBox(width: gap),
                SizedBox(
                  width: width,
                  height: heights[b.fullName],
                  child: MediaQuery(
                    data: MediaQueryData(
                      size: Size(width, heights[b.fullName]!),
                    ),
                    child: app(screen(b, intros[i])),
                  ),
                ),
              ],
            ],
          ),
        ),
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Container).first,
        matchesGoldenFile('shots/book_intro_all/sheet_${s + 1}.png'),
      );
    });
  }
}
