import 'package:easy_bible_app/models/bible_card_layout.dart';
import 'package:easy_bible_app/widgets/bible_card_layouts/card_designs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const short = '여호와는 나의 목자시니 내게 부족함이 없으리로다';
final long = List.generate(
  8,
  (i) => '${i + 4}절: 사랑은 오래 참고 사랑은 온유하며 시기하지 아니하며 '
      '사랑은 자랑하지 아니하며 교만하지 아니하며 무례히 행하지 아니하며',
).join('\n');

Widget card(CardLayoutType type, String verse, {double textScale = 1}) =>
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: FittedBox(
            child: BibleCardDesign(
              type: type,
              verse: verse,
              reference: '데살로니가전서 5:16-18',
              shareTitle: '오늘의 말씀',
            ),
          ),
        ),
      ),
    );

void main() {
  test('레이아웃 10종, 이름 목록과 순서가 맞다', () {
    expect(CardLayoutType.values, hasLength(10));
    expect(
      BibleCardLayout.layouts.map((l) => l.type),
      CardLayoutType.values,
    );
  });

  for (final type in CardLayoutType.values) {
    testWidgets('${type.name}: 짧은 말씀·아주 긴 말씀·큰 글자 설정에서도 넘치지 않는다',
        (tester) async {
      for (final (verse, scale) in [(short, 1.0), (long, 1.0), (long, 2.0)]) {
        await tester.pumpWidget(card(type, verse, textScale: scale));
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(BibleCardDesign)),
          BibleCardDesign.size,
        );
      }
    });
  }
}
