// 공유 카드 캡처: flutter test tool/card_shots_test.dart --update-goldens
// 결과는 tool/shots/cards/ 에 생긴다.
import 'dart:io';

import 'package:easy_bible_app/models/bible_card_layout.dart';
import 'package:easy_bible_app/widgets/bible_card_layouts/card_designs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadFonts() async {
  Future<void> load(String family, Iterable<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
      );
    }
    await loader.load();
  }

  await load('ChosunCentennial', ['assets/fonts/ChosunCentennial_ttf.ttf']);
  await load('MaterialIcons', [
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
  await load(
    'Pretendard',
    Directory('assets/fonts')
        .listSync()
        .map((e) => e.path)
        .where((p) => p.contains('Pretendard-')),
  );
}

const samples = [
  (
    'short',
    '하나님이 세상을 이처럼 사랑하사 독생자를 주셨으니 이는 그를 믿는 자마다 멸망하지 않고 영생을 얻게 하려 하심이라',
    '요한복음 3:16',
    '오늘의 말씀',
  ),
  (
    'long',
    '4절: 사랑은 오래 참고 사랑은 온유하며 시기하지 아니하며 사랑은 자랑하지 아니하며 교만하지 아니하며\n'
        '5절: 무례히 행하지 아니하며 자기의 유익을 구하지 아니하며 성내지 아니하며 악한 것을 생각하지 아니하며\n'
        '6절: 불의를 기뻐하지 아니하며 진리와 함께 기뻐하고\n'
        '7절: 모든 것을 참으며 모든 것을 믿으며 모든 것을 바라며 모든 것을 견디느니라',
    '고린도전서 13:4-7',
    '성경 말씀',
  ),
];

void main() {
  setUpAll(loadFonts);

  for (final (name, verse, ref, title) in samples) {
    testWidgets('카드 모아보기 $name', (tester) async {
      const cell = Size(1080, 1350);
      const gap = 60.0;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(
        cell.width * 5 + gap * 6,
        cell.height * 2 + gap * 3,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Container(
            color: const Color(0xFFDDDAD4),
            padding: const EdgeInsets.all(gap),
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final t in CardLayoutType.values)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BibleCardDesign(
                      type: t,
                      verse: verse,
                      reference: ref,
                      shareTitle: title,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(Wrap),
        matchesGoldenFile('shots/cards/all_$name.png'),
      );
    });
  }

  for (final t in CardLayoutType.values) {
    testWidgets('카드 ${t.name}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = BibleCardDesign.size;
      addTearDown(tester.view.reset);
      final (_, verse, ref, title) = samples.first;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BibleCardDesign(
            type: t,
            verse: verse,
            reference: ref,
            shareTitle: title,
          ),
        ),
      );
      await expectLater(
        find.byType(BibleCardDesign),
        matchesGoldenFile(
          'shots/cards/${t.index + 1}_${t.name}.png',
        ),
      );
    });
  }
}
