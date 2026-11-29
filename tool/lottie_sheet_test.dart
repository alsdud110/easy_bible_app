// 로티 모아보기: flutter test tool/lottie_sheet_test.dart --update-goldens
// 앱처럼 ThemedLottie(강조색 덮어쓰기)로 그린 프레임 4장씩. tool/shots/lottie/
import 'package:easy_bible_app/theme/app_theme.dart';
import 'package:easy_bible_app/widgets/themed_lottie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

import 'card_shots_test.dart' show loadFonts;

const lotties = [
  ('loading', '로딩 (공통)', true),
  ('pray', '오늘의 말씀 카드', true),
  ('bible_book', '온보딩1 · 퀴즈 홈', true),
  ('calender', '온보딩2 · 플랜', true),
  ('Microsoft Designer', '온보딩3 · 말씀 카드', true),
  ('note', '온보딩4 · 묵상 기록', true),
  ('reload', '플랜 초기화 다이얼로그', true),
  ('success', '플랜 시작 · 퀴즈 결과', true),
  ('trophy', '플랜 완료 · 퀴즈 만점', true),
  ('celebration', '플랜 완료 · 퀴즈 완료', true),
  ('sparkle', '퀴즈 정답 (금색)', false),
  ('theme_toggler', '메뉴 테마 전환 (원색)', false),
];

void main() {
  setUpAll(loadFonts);

  for (final dark in [false, true]) {
    testWidgets('로티 모아보기 ${dark ? 'dark' : 'light'}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1260, 12 * 230 + 20);
      addTearDown(tester.view.reset);
      final controllers = [
        for (var i = 0; i < 12 * 4; i++)
          AnimationController(vsync: tester, value: (i % 4 + 0.5) / 4),
      ];
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? appThemeDark : appTheme,
        home: Builder(builder: (context) {
          final cs = Theme.of(context).colorScheme;
          return Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(children: [
                for (final (i, (name, where, themed)) in lotties.indexed)
                  SizedBox(
                    height: 230,
                    child: Row(children: [
                      SizedBox(
                        width: 300,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${i + 1}. $name',
                                style: TextStyle(
                                    fontFamily: 'Pretendard',
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface)),
                            Text(where,
                                style: TextStyle(
                                    fontFamily: 'Pretendard',
                                    fontSize: 20,
                                    color: cs.onSurface.withValues(alpha: .6))),
                          ],
                        ),
                      ),
                      for (var f = 0; f < 4; f++)
                        Container(
                          width: 220,
                          height: 220,
                          margin: const EdgeInsets.only(right: 12),
                          color: cs.surface,
                          child: themed
                              ? ThemedLottie.asset('assets/lottie/$name.json',
                                  controller: controllers[i * 4 + f])
                              : Lottie.asset('assets/lottie/$name.json',
                                  controller: controllers[i * 4 + f]),
                        ),
                    ]),
                  ),
              ]),
            ),
          );
        }),
      ));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
        await tester.pump();
      }
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('shots/lottie/sheet_${dark ? 'dark' : 'light'}.png'));
      for (final c in controllers) {
        c.dispose();
      }
    });
  }
}
