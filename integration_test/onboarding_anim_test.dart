// 온보딩 그림 등장 애니메이션을 시간 간격으로 캡처한다.
// flutter test integration_test/onboarding_anim_test.dart -d <시뮬레이터>
import 'package:easy_bible_app/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'book_intro_flow_test.dart' show waitFor, settle, shot;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('온보딩 애니메이션', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('onboarding_completed');
    app.main();
    await waitFor(tester, find.text('다음'), seconds: 40);
    await settle(tester, 2000);
    for (var page = 2; page <= 4; page++) {
      await tester.tap(find.text('다음'));
      var t = 0;
      for (final at in [300, 700, 1100, 1600, 2200]) {
        await settle(tester, at - t);
        t = at;
        await shot(tester, 'anim_p${page}_${at}ms');
      }
      await settle(tester, 800);
    }
    await prefs.setBool('onboarding_completed', true);
  });
}
