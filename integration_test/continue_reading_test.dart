// 이어 읽기, 읽은 장 표시, 화면 항상 켜기를 실제 앱에서 눌러 본다.
// flutter test integration_test/continue_reading_test.dart -d <시뮬레이터>
import 'package:easy_bible_app/main.dart' as app;
import 'package:easy_bible_app/screens/bible/verse_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'book_intro_flow_test.dart' show waitFor, settle, shot;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('이어 읽기·읽은 장·화면 항상 켜기', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    for (final k in ['bible_language', 'last_read', 'read_chapters', 'keep_screen_on']) {
      await prefs.remove(k);
    }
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
    await waitFor(tester, find.text('창'));
    expect(find.text('이어 읽기'), findsNothing);

    // 창세기 2장 → 1절 → 본문, 끝까지 내리기
    await tester.tap(find.text('창').first);
    await waitFor(tester, find.text('창세기 소개'));
    await settle(tester);
    await tester.tap(find.text('2').first);
    await settle(tester, 1500);
    await tester.tap(find.text('1').first);
    await waitFor(tester, find.byType(VerseListView));
    await settle(tester, 2000);
    final reader = find.descendant(
        of: find.byType(VerseListView),
        matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down));
    for (var i = 0; i < 10; i++) {
      final pos = tester.state<ScrollableState>(reader.first).position;
      pos.jumpTo(pos.maxScrollExtent);
      await settle(tester, 300);
    }
    expect(prefs.getStringList('read_chapters'), contains('0:2'));

    // 화면 항상 켜기
    await tester.tap(find.byIcon(Icons.lightbulb_outline));
    await settle(tester);
    expect(find.text('읽는 동안 화면이 꺼지지 않아요'), findsOneWidget);
    expect(await WakelockPlus.enabled, isTrue);
    expect(prefs.getBool('keep_screen_on'), isTrue);
    await shot(tester, 'c1_keep_screen_on');

    // 책 목록의 이어 읽기 → 창세기 2장
    await tester.tap(find.byIcon(Icons.home_rounded).first);
    await settle(tester, 1500);
    await waitFor(tester, find.text('이어 읽기'));
    expect(find.text('창세기 2장'), findsOneWidget);
    await shot(tester, 'c2_continue');
    await tester.tap(find.text('창세기 2장'));
    await settle(tester, 2000);
    await waitFor(tester, find.byType(VerseListView));
    expect(tester.widget<VerseListView>(find.byType(VerseListView)).chapter, 2);

    // 장 목록에 2장만 체크
    await tester.tap(find.text('창세기').first);
    await waitFor(tester, find.text('창세기 소개'));
    await settle(tester, 1500);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await shot(tester, 'c3_read_check');

    await resetPrefs(prefs);
  });
}

// 시뮬레이터에 설정이 남지 않게 되돌린다.
Future<void> resetPrefs(SharedPreferences prefs) async {
  await WakelockPlus.disable();
  for (final k in ['last_read', 'read_chapters', 'keep_screen_on']) {
    await prefs.remove(k);
  }
}
