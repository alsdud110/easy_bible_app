// 앱스토어·플레이스토어 등록용 화면 7장을 실제 앱에서 찍는다.
// 상태바까지 담으려고 기기 화면 캡처는 tool/store_shots.sh가 한다.
// 이 테스트는 각 화면에서 'STORE_SHOT <이름>'을 찍고 캡처할 시간을 기다린다.
// 광고를 숨기려면 --dart-define=STORE_SHOTS=true 로 실행한다.
import 'dart:convert';

import 'package:easy_bible_app/main.dart' as app;
import 'package:easy_bible_app/models/favorite_verse.dart';
import 'package:easy_bible_app/models/highlight_verse.dart';
import 'package:easy_bible_app/models/plan_progress.dart';
import 'package:easy_bible_app/models/today_verse_model.dart';
import 'package:easy_bible_app/providers/quiz_provider.dart';
import 'package:easy_bible_app/screens/quiz/quiz_play_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'book_intro_flow_test.dart' show waitFor, settle, shot;

const _hostCapture = bool.fromEnvironment('STORE_HOST');

Future<void> storeShot(WidgetTester tester, String name) async {
  await settle(tester, 1500);
  if (!_hostCapture) return shot(tester, name);
  // ignore: avoid_print
  print('STORE_SHOT $name');
  await settle(tester, 5000);
}

// 화면마다 뒤로 버튼 모양이 달라 맨 위 화면을 직접 닫는다
Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
}

// 작은 화면에서는 홈 바로가기 줄이 화면 밖이라 보일 때까지 내린 뒤 누른다
Future<void> _tapHomeRow(WidgetTester tester, String label) async {
  final row = find.text(label).hitTestable();
  await tester.scrollUntilVisible(row, 150,
      scrollable: find.byType(Scrollable).first);
  await settle(tester, 500);
  await tester.tap(row.first);
}

Future<void> _seed() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  await prefs.setBool('onboarding_completed', true);
  // 안내 오버레이는 이미 본 것으로
  await prefs.setBool('swipe_chapter_hint_shown', true);
  await prefs.setBool('book_intro_verse_tap_hint_shown', true);
  await prefs.setString('bible_sub_language', 'BibleLanguage.okb');

  // 오늘의 말씀: 시편 133:1을 오늘 뽑은 것으로
  final today = DateTime.now();
  await prefs.setString(
      'lastVerseDate', '${today.year}-${today.month}-${today.day}');
  final todayVerse = todayVerses.firstWhere((v) => v.ref == '시편 133:1');
  await prefs.setInt('todayVerseIdx', todayVerses.indexOf(todayVerse));
  // 말씀 카드는 눈에 띄는 '밤하늘' 디자인으로
  await prefs.setInt('selectedLayoutIndex', 9);

  final krv = (json.decode(await rootBundle.loadString('assets/bible_krv.json'))
          as Map<String, dynamic>)
      .cast<String, String>();
  final now = DateTime.now();
  FavoriteVerse fav(String short, String full, int ch, int from, int to,
      int minutesAgo) {
    final text = [for (var v = from; v <= to; v++) krv['$short$ch:$v']!]
        .join(' ');
    return FavoriteVerse(
      bookName: full,
      chapter: ch,
      startVerse: from,
      endVerse: to,
      reference: from == to ? '$full $ch:$from' : '$full $ch:$from-$to',
      text: text,
      createdAt: now.subtract(Duration(minutes: minutesAgo)),
    );
  }

  final favorites = [
    fav('잠', '잠언', 3, 5, 5, 1),
    fav('롬', '로마서', 8, 28, 28, 3),
    fav('빌', '빌립보서', 4, 13, 13, 6),
    fav('요', '요한복음', 3, 16, 17, 9),
    fav('마', '마태복음', 5, 8, 8, 12),
  ];
  await prefs.setString('favorite_verses',
      json.encode(favorites.map((f) => f.toJson()).toList()));

  HighlightVerse hl(int verse, HighlightColor color) => HighlightVerse(
        bookName: '마태복음',
        chapter: 5,
        startVerse: verse,
        endVerse: verse,
        color: color,
        createdAt: now,
      );
  await prefs.setString(
      'bible_highlights',
      json.encode([
        hl(3, HighlightColor.orange).toJson(),
        hl(6, HighlightColor.green).toJson(),
      ]));

  // 365일 플랜 4일째, 1~3일 완료
  final start = DateTime(now.year, now.month, now.day)
      .subtract(const Duration(days: 3));
  String day(int d) {
    final t = start.add(Duration(days: d - 1));
    return '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
  }

  final plan = PlanProgress(
    id: 'store',
    planType: PlanType.day365,
    planName: PlanType.day365.title,
    startDate: start,
    completedDays: {1, 2, 3},
    completedDayDates: {1: day(1), 2: day(2), 3: day(3)},
  );
  await prefs.setString(
      'plan_progress_multi', json.encode({'day365': plan.toJson()}));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('스토어 스크린샷', (tester) async {
    await _seed();
    app.main();
    final onError = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exceptionAsString().contains('ListTile background color')) return;
      onError?.call(d);
    };

    // 1. 홈
    await waitFor(tester, find.text('전체 성경'), seconds: 40);
    await settle(tester, 2500);
    await storeShot(tester, '01_home');

    // 2. 읽기: 마태복음 5장 (하이라이트·북마크, OKB 현대어 함께 보기)
    await tester.tap(find.text('전체 성경'));
    await settle(tester, 1500);
    await waitFor(tester, find.text('시'));
    await tester.tap(find.text('마').first);
    await waitFor(tester, find.text('마태복음 소개'));
    await settle(tester);
    await tester.tap(find.text('5').first);
    await settle(tester, 1500);
    await tester.tap(find.text('1').first);
    await settle(tester, 2500);
    await storeShot(tester, '02_reading');

    // 3. 단어 검색: 사랑
    await tester.tap(find.byIcon(Icons.home_rounded).first);
    await settle(tester, 1500);
    await tester.tap(find.text('단어 검색').first);
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '사랑');
    await settle(tester, 3000);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester, 1500);
    await storeShot(tester, '03_search');

    // 4. 365일 플랜
    await tester.tap(find.byIcon(Icons.home_rounded).first);
    await settle(tester, 1500);
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await settle(tester, 1500);
    await tester.tap(find.text('성경일독(플랜)'));
    await settle(tester, 1500);
    await tester.tap(find.text(PlanType.day365.title).last);
    await settle(tester, 2500);
    await storeShot(tester, '04_plan');

    // 5. 말씀 카드: 홈의 오늘의 말씀 공유
    await _back(tester);
    await settle(tester, 1500);
    await tester.tap(find.byIcon(Icons.share_rounded).first);
    await settle(tester, 3000);
    await storeShot(tester, '05_card');

    // 6. 북마크
    await _back(tester);
    await settle(tester, 1500);
    await _tapHomeRow(tester, '북마크');
    await settle(tester, 2000);
    await storeShot(tester, '06_bookmarks');

    // 7. 퀴즈
    await _back(tester);
    await settle(tester, 1500);
    await _tapHomeRow(tester, '성경퀴즈');
    await settle(tester, 2500);
    await tester.tap(find.text('보통'));
    await tester.tap(find.text('객관식'));
    await settle(tester, 500);
    await tester.tap(find.text('퀴즈 시작하기'));
    await waitFor(tester, find.byType(QuizPlayScreen));
    await settle(tester, 2500);
    // 정답을 골라 '정답이에요!'가 보이게
    final question = Provider.of<QuizProvider>(
            tester.element(find.byType(QuizPlayScreen)),
            listen: false)
        .currentQuestion!;
    await tester.tap(find.text(question.options![question.correctIndex!]).last);
    await settle(tester, 1500);
    await storeShot(tester, '07_quiz');
  });
}
