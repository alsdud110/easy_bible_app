// 고른 절(마태복음 6:30)로 들어가면 그 절이 화면 위쪽에 보여야 한다. 함께 보기(WEB)가 늦게 와도.
// flutter test integration_test/scroll_to_verse_test.dart -d <시뮬레이터>
import 'package:easy_bible_app/main.dart' as app;
import 'package:easy_bible_app/providers/language_provider.dart';
import 'package:easy_bible_app/screens/bible/verse_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'book_intro_flow_test.dart' show waitFor, settle, shot;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('마태복음 6:30으로 정확히 이동', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    await prefs.setString('bible_language', BibleLanguage.okb.toString());
    await prefs.setString('bible_sub_language', BibleLanguage.web.toString());
    await prefs.setString('last_read', '39:6:30');
    app.main();

    await waitFor(tester, find.text('전체 성경'), seconds: 40);
    await settle(tester);
    await tester.tap(find.text('전체 성경'));
    await settle(tester, 1500);
    await waitFor(tester, find.text('마태복음 6장'));
    await tester.tap(find.text('마태복음 6장'));
    await waitFor(tester, find.byType(VerseListView));
    await settle(tester, 3000);
    await shot(tester, 'scroll_mt6_30');

    final list = tester.getRect(find.byType(ListView).last);
    final verse30 = find.descendant(
        of: find.byType(VerseListView), matching: find.text('30'));
    expect(verse30, findsOneWidget);
    final y = tester.getRect(verse30).top;
    expect(y, inInclusiveRange(list.top, list.top + list.height * 0.5),
        reason: '30절 위치 $y, 목록 $list');
  });
}
