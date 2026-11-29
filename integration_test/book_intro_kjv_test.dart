// 실제 앱에서 책 소개 → 장·절 이동을 눌러 본다.
// flutter test integration_test/book_intro_flow_test.dart -d <시뮬레이터>
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_bible_app/main.dart' as app;
import 'package:easy_bible_app/screens/bible/book_intro_screen.dart';
import 'package:easy_bible_app/screens/bible/verse_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> waitFor(WidgetTester tester, Finder f, {int seconds = 20}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (f.evaluate().isNotEmpty) return;
  }
  throw TestFailure('찾지 못함: $f');
}

Future<void> settle(WidgetTester tester, [int ms = 1200]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 지금 화면을 앱 Documents/shots/에 PNG로 남긴다.
Future<void> shot(WidgetTester tester, String name) async {
  final ro = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final image = await tester.runAsync(() => ro.toImage(pixelRatio: 3));
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  // 시뮬레이터는 맥 경로에 바로 쓸 수 있다.
  final f = File('$shotDir/$name.png');
  await tester.runAsync(() async {
    await f.parent.create(recursive: true);
    await f.writeAsBytes(bytes!.buffer.asUint8List());
  });
  debugPrint('SHOT ${f.path}');
}

final introList = find.descendant(
  of: find.byType(BookIntroScreen),
  matching: find.byType(Scrollable),
);

/// 핵심 구절 본문이 늦게 채워져 길이가 바뀌므로, 길이가 멈출 때까지 기다렸다가 끝으로 내린다.
Future<void> toEnd(WidgetTester tester) async {
  ScrollPosition pos() =>
      tester.state<ScrollableState>(introList.first).position;
  // 3초 동안 길이가 그대로면 다 채워진 것으로 본다.
  var last = -1.0, still = 0;
  for (var i = 0; i < 100 && still < 10; i++) {
    final now = pos().maxScrollExtent;
    still = now == last ? still + 1 : 0;
    last = now;
    await settle(tester, 300);
  }
  // 목록은 화면 밖 항목을 늦게 그려서, 끝으로 갈 때마다 길이가 늘 수 있다.
  for (var i = 0; i < 10; i++) {
    pos().jumpTo(pos().maxScrollExtent);
    await settle(tester, 300);
    if (pos().pixels >= pos().maxScrollExtent) break;
  }
}

/// 화면에 보이는(뷰포트 안) 글자인지
bool onScreen(WidgetTester tester, Finder f) {
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  return f.evaluate().any((e) {
    final r = tester.getRect(find.byWidget(e.widget).first);
    return r.top >= 0 && r.bottom <= size.height && r.height > 0;
  });
}

const shotDir = String.fromEnvironment('SHOT_DIR', defaultValue: '/tmp/easy_bible_shots');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('KJV 모드 책 소개: 진입, 핵심 구절로 이동', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    await prefs.setString('bible_language', 'BibleLanguage.english');
    app.main();
    final onError = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exceptionAsString().contains('ListTile background color')) return;
      onError?.call(d);
    };

    await waitFor(tester, find.text('전체 성경'), seconds: 40);
    await settle(tester);
    await tester.tap(find.text('전체 성경'));
    await settle(tester, 1500);
    await waitFor(tester, find.text('Joh'));
    await tester.tap(find.text('Joh').first);
    await waitFor(tester, find.text('About John'));
    await settle(tester);
    await shot(tester, 'en_1_chapter_selector');
    await tester.tap(find.text('About John'));
    await waitFor(tester, find.byType(BookIntroScreen));
    await settle(tester, 1500);
    await shot(tester, 'en_2_intro_john');
    await tester.scrollUntilVisible(find.text('John 3:16'), 200,
        scrollable: introList.first);
    await tester.drag(introList.first, const Offset(0, -200));
    await settle(tester);
    await tester.tap(find.text('John 3:16'));
    await settle(tester, 3000);
    await waitFor(tester, find.byType(VerseListView));
    final list = tester.widget<VerseListView>(find.byType(VerseListView));
    expect((list.chapter, list.selectedVerse), (3, 16));
    final verse = find.textContaining('only begotten', findRichText: true);
    await waitFor(tester, verse);
    await settle(tester, 1500);
    await shot(tester, 'en_3_john_3_16');
    expect(onScreen(tester, verse), isTrue);
    await prefs.remove('bible_language');
  });
}
