// 아이콘·로티 점검용 화면 캡처: 온보딩 4장 → 홈 → 메뉴 → 북마크(빈 화면)
// flutter test integration_test/icon_tour_test.dart -d <시뮬레이터>
import 'package:easy_bible_app/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'book_intro_flow_test.dart' show waitFor, settle, shot;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('아이콘 투어', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('onboarding_completed');
    await prefs.remove('bible_language');
    app.main();

    await waitFor(tester, find.text('다음'), seconds: 40);
    for (var i = 1; i <= 4; i++) {
      await settle(tester, 1800);
      await shot(tester, 'i_onboarding_$i');
      await tester.tap(find.text(i < 4 ? '다음' : '시작하기'));
    }
    await waitFor(tester, find.text('전체 성경'), seconds: 20);
    await settle(tester, 2000);
    await shot(tester, 'i_home');
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await settle(tester, 1500);
    await tester.tap(find.text('성경일독(플랜)'));
    await settle(tester, 1500);
    await shot(tester, 'i_drawer');
    await tester.tap(find.text('북마크').last);
    await settle(tester, 1500);
    await shot(tester, 'i_bookmarks');
    await prefs.setBool('onboarding_completed', true);
  });
}
