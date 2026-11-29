import 'package:easy_bible_app/utils/keep_words.dart';
import 'package:flutter/material.dart';

import '../../models/bible_card_layout.dart';

const _serif = 'ChosunCentennial';
const _sans = 'Pretendard';

/// 공유용 말씀 카드(1080×1350). 레이아웃마다 배경과 배치만 다르고
/// 말씀은 남은 칸에 맞게 글자 크기를 줄여 넘치지 않게 한다.
class BibleCardDesign extends StatelessWidget {
  final CardLayoutType type;
  final String verse;
  final String reference;
  final String shareTitle;

  const BibleCardDesign({
    super.key,
    required this.type,
    required this.verse,
    required this.reference,
    required this.shareTitle,
  });

  static const size = Size(1080, 1350);

  String get _date {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}.${two(d.month)}.${two(d.day)}';
  }

  @override
  Widget build(BuildContext context) {
    // 기기 글자 크기 설정과 무관하게 항상 같은 이미지가 나와야 한다.
    return MediaQuery.withNoTextScaling(
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox.fromSize(
          size: size,
          child: switch (type) {
            CardLayoutType.paper => _paper(),
            CardLayoutType.ink => _ink(),
            CardLayoutType.burgundy => _burgundy(),
            CardLayoutType.sage => _sage(),
            CardLayoutType.dawn => _dawn(),
            CardLayoutType.frame => _frame(),
            CardLayoutType.editorial => _editorial(),
            CardLayoutType.split => _split(),
            CardLayoutType.arch => _arch(),
            CardLayoutType.night => _night(),
          },
        ),
      ),
    );
  }

  // 1. 종이: 미색 바탕, 왼쪽 정렬, 버건디 짧은 선
  Widget _paper() {
    const ink = Color(0xFF1F1B16);
    const accent = Color(0xFF822C28);
    return _Page(
      color: const Color(0xFFF7F4EE),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(shareTitle, _date,
              color: accent, dateColor: const Color(0xFF8A8075)),
          Expanded(child: _Verse(verse, color: ink)),
          Container(width: 56, height: 3, color: accent),
          const SizedBox(height: 28),
          _Ref(reference, color: ink),
          const SizedBox(height: 72),
          const _Brand(color: Color(0xFFA39A8E)),
        ],
      ),
    );
  }

  // 2. 먹: 짙은 바탕, 가운데 정렬, 금박 포인트
  Widget _ink() {
    const gold = Color(0xFFC9A55C);
    return _Page(
      color: const Color(0xFF141312),
      child: Column(
        children: [
          _Label(shareTitle, color: gold),
          Expanded(
            child: _Verse(
              verse,
              color: const Color(0xFFF3EEE6),
              align: TextAlign.center,
            ),
          ),
          _Ref('— $reference', color: gold),
          const SizedBox(height: 72),
          const _Brand(color: Color(0xFF6E675E)),
        ],
      ),
    );
  }

  // 3. 버건디: 가름끈 색 전면, 큰 따옴표
  Widget _burgundy() {
    const cream = Color(0xFFF7EFE6);
    return _Page(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8E312C), Color(0xFF64201D)],
      ),
      behind: [
        Positioned(
          left: 80,
          top: 150,
          child: Text(
            '“',
            style: TextStyle(
              fontFamily: _serif,
              fontSize: 320,
              height: 1,
              color: cream.withValues(alpha: 0.14),
            ),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(shareTitle, _date,
              color: cream, dateColor: cream.withValues(alpha: 0.6)),
          Expanded(child: _Verse(verse, color: cream, top: 230)),
          Row(
            children: [
              Container(
                  width: 40, height: 2, color: cream.withValues(alpha: 0.7)),
              const SizedBox(width: 20),
              Flexible(child: _Ref(reference, color: cream)),
            ],
          ),
          const SizedBox(height: 72),
          _Brand(color: cream.withValues(alpha: 0.55)),
        ],
      ),
    );
  }

  // 4. 세이지: 옅은 초록, 가운데 정렬, 알약 모양 출처
  Widget _sage() {
    const green = Color(0xFF2F3B2A);
    return _Page(
      color: const Color(0xFFE4E8DD),
      child: Column(
        children: [
          _Label(shareTitle, color: const Color(0xFF5B6B52)),
          Expanded(
            child: _Verse(verse, color: green, align: TextAlign.center),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: green.withValues(alpha: 0.5), width: 2),
            ),
            child: _Ref(reference, color: green, size: 30),
          ),
          const SizedBox(height: 72),
          const _Brand(color: Color(0xFF7D8A74)),
        ],
      ),
    );
  }

  // 5. 새벽: 흐린 빛 번짐 위에 반투명 판
  Widget _dawn() {
    const ink = Color(0xFF2A2522);
    // 블러 필터는 기기에서 격자 자국이 생겨서, 원형 그라데이션으로 빛 번짐을 낸다.
    Widget glow(double cx, double cy, double r, Color c) => Positioned(
          left: cx - r,
          top: cy - r,
          child: Container(
            width: r * 2,
            height: r * 2,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [c, c.withValues(alpha: 0)],
              ),
            ),
          ),
        );
    return Stack(
      children: [
        Positioned.fill(
          child: Stack(
            children: [
              Container(color: const Color(0xFFF6F0EA)),
              glow(160, 200, 820, const Color(0xFFF5C6AE)),
              glow(960, 640, 760, const Color(0xFFD8CBF0)),
              glow(240, 1260, 820, const Color(0xFFC6DCEF)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(72, 96, 72, 80),
          child: Column(
            children: [
              _Label(shareTitle, color: ink.withValues(alpha: 0.7)),
              const SizedBox(height: 48),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(64, 24, 64, 56),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(48),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.8),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child:
                            _Verse(verse, color: ink, align: TextAlign.center),
                      ),
                      _Ref(reference, color: ink.withValues(alpha: 0.75)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 56),
              _Brand(color: ink.withValues(alpha: 0.45)),
            ],
          ),
        ),
      ],
    );
  }

  // 6. 액자: 흰 바탕에 가는 테두리, 출처 양옆 선
  Widget _frame() {
    const ink = Color(0xFF1F1B16);
    final line =
        Container(width: 48, height: 1.5, color: ink.withValues(alpha: 0.5));
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(48),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: ink.withValues(alpha: 0.8), width: 1.5),
        ),
        padding: const EdgeInsets.fromLTRB(72, 72, 72, 56),
        child: Column(
          children: [
            _Label(shareTitle, color: ink.withValues(alpha: 0.55)),
            Expanded(
              child: _Verse(verse, color: ink, align: TextAlign.center),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                line,
                const SizedBox(width: 24),
                Flexible(child: _Ref(reference, color: ink)),
                const SizedBox(width: 24),
                line,
              ],
            ),
            const SizedBox(height: 64),
            _Brand(color: ink.withValues(alpha: 0.4)),
          ],
        ),
      ),
    );
  }

  // 7. 매거진: 출처를 큰 제목으로, 위아래 굵은 선
  Widget _editorial() {
    const ink = Color(0xFF111111);
    return _Page(
      color: const Color(0xFFFAFAF7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(shareTitle, _date,
              color: ink, dateColor: ink.withValues(alpha: 0.55)),
          const SizedBox(height: 24),
          Container(height: 4, color: ink),
          const SizedBox(height: 48),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              reference,
              style: const TextStyle(
                fontFamily: _sans,
                fontSize: 92,
                fontWeight: FontWeight.w800,
                letterSpacing: -2.5,
                height: 1.1,
                color: ink,
              ),
            ),
          ),
          Expanded(
            child: _Verse(
              verse,
              color: ink.withValues(alpha: 0.85),
              alignment: Alignment.topLeft,
              top: 48,
            ),
          ),
          Container(height: 1.5, color: ink.withValues(alpha: 0.3)),
          const SizedBox(height: 28),
          _Brand(color: ink.withValues(alpha: 0.5)),
        ],
      ),
    );
  }

  // 8. 스플릿: 위는 짙은 올리브에 출처, 아래는 미색에 말씀
  Widget _split() {
    const olive = Color(0xFF2E3A2F);
    const cream = Color(0xFFF4EFE6);
    return Column(
      children: [
        Container(
          height: 470,
          width: double.infinity,
          color: olive,
          padding: const EdgeInsets.fromLTRB(96, 96, 96, 64),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(shareTitle, _date,
                  color: cream, dateColor: cream.withValues(alpha: 0.6)),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  reference,
                  style: const TextStyle(
                    fontFamily: _sans,
                    fontSize: 80,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -2,
                    color: cream,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: cream,
            padding: const EdgeInsets.fromLTRB(96, 0, 96, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _Verse(verse, color: olive)),
                const _Brand(color: Color(0xFF8C8F80)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 9. 아치: 미색 바탕에 테라코타 아치 창
  Widget _arch() {
    const terracotta = Color(0xFFA9583A);
    const brown = Color(0xFF4A3B30);
    return _Page(
      color: const Color(0xFFF1E9DE),
      padding: const EdgeInsets.fromLTRB(96, 96, 96, 80),
      child: Column(
        children: [
          _Label(shareTitle, color: terracotta),
          const SizedBox(height: 48),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(60, 150, 60, 40),
              decoration: const BoxDecoration(
                color: terracotta,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(420),
                  bottom: Radius.circular(24),
                ),
              ),
              child: _Verse(
                verse,
                color: const Color(0xFFFBF4EC),
                align: TextAlign.center,
                max: 58,
              ),
            ),
          ),
          const SizedBox(height: 48),
          _Ref(reference, color: brown),
          const SizedBox(height: 40),
          const _Brand(color: Color(0xFF9C8C7C)),
        ],
      ),
    );
  }

  // 10. 밤하늘: 남색 그라디언트에 위쪽 빛
  Widget _night() {
    const light = Color(0xFFF5F1E8);
    const gold = Color(0xFFE9C77B);
    return _Page(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1B2A48), Color(0xFF0D1424)],
      ),
      behind: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -1.1),
                radius: 0.9,
                colors: [
                  gold.withValues(alpha: 0.28),
                  gold.withValues(alpha: 0)
                ],
              ),
            ),
          ),
        ),
      ],
      child: Column(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: gold,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: gold.withValues(alpha: 0.8), blurRadius: 24)
              ],
            ),
          ),
          const SizedBox(height: 32),
          _Label(shareTitle, color: gold.withValues(alpha: 0.9)),
          Expanded(
            child: _Verse(verse, color: light, align: TextAlign.center),
          ),
          _Ref(reference, color: gold),
          const SizedBox(height: 72),
          _Brand(color: light.withValues(alpha: 0.4)),
        ],
      ),
    );
  }
}

/// 바탕(색 또는 그라디언트) + 여백
class _Page extends StatelessWidget {
  final Color? color;
  final Gradient? gradient;
  final List<Widget> behind;
  final EdgeInsets padding;
  final Widget child;

  const _Page({
    this.color,
    this.gradient,
    this.behind = const [],
    this.padding = const EdgeInsets.fromLTRB(96, 96, 96, 80),
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, gradient: gradient),
      child: Stack(
        children: [
          ...behind,
          Positioned.fill(child: Padding(padding: padding, child: child)),
        ],
      ),
    );
  }
}

/// 말씀 본문. 주어진 칸에 들어가는 가장 큰 글자 크기를 고른다.
class _Verse extends StatelessWidget {
  final String text;
  final Color color;
  final TextAlign align;
  final Alignment? alignment;
  final double max;
  final double top;

  const _Verse(
    this.text, {
    required this.color,
    this.align = TextAlign.left,
    this.alignment,
    this.max = 64,
    this.top = 56,
  });

  static const _min = 18.0;
  static const _height = 1.75;

  TextStyle _style(double size) => TextStyle(
        fontFamily: _serif,
        fontSize: size,
        height: _height,
        letterSpacing: -0.3,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    final shown = keepWords(text);
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 56),
      child: LayoutBuilder(
        builder: (context, box) {
          var size = max;
          while (size > _min) {
            final painter = TextPainter(
              text: TextSpan(text: shown, style: _style(size)),
              textAlign: align,
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: box.maxWidth);
            final fits = painter.height <= box.maxHeight;
            painter.dispose();
            if (fits) break;
            size -= 2;
          }
          return Align(
            alignment: alignment ??
                (align == TextAlign.center
                    ? Alignment.center
                    : Alignment.centerLeft),
            child: Text(
              shown,
              textAlign: align,
              style: _style(size),
              // 가장 작은 글자로도 넘치면 들어가는 줄까지만 보여 준다.
              maxLines:
                  (box.maxHeight / (size * _height)).floor().clamp(1, 999),
              overflow: TextOverflow.ellipsis,
            ),
          );
        },
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final Color color;
  const _Label(this.text, {required this.color});

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontFamily: _sans,
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: 4,
          color: color,
        ),
      );
}

/// 왼쪽 제목 + 오른쪽 날짜
class _Header extends StatelessWidget {
  final String title;
  final String date;
  final Color color;
  final Color dateColor;
  const _Header(this.title, this.date,
      {required this.color, required this.dateColor});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          _Label(title, color: color),
          const Spacer(),
          Text(
            date,
            style: TextStyle(
              fontFamily: _sans,
              fontSize: 26,
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
              color: dateColor,
            ),
          ),
        ],
      );
}

class _Ref extends StatelessWidget {
  final String text;
  final Color color;
  final double size;
  const _Ref(this.text, {required this.color, this.size = 32});

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: _sans,
          fontSize: size,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: color,
        ),
      );
}

class _Brand extends StatelessWidget {
  final Color color;
  const _Brand({required this.color});

  @override
  Widget build(BuildContext context) => Text(
        'All in Bible',
        style: TextStyle(
          fontFamily: _sans,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
          color: color,
        ),
      );
}
